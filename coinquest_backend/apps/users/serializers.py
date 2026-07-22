from django.contrib.auth import get_user_model
from rest_framework import serializers
from .models import ParentInvite, ParentChildLink

User = get_user_model()


class SeniorSignupSerializer(serializers.ModelSerializer):
    """16-18 users — no parent link needed, straightforward signup."""
    password = serializers.CharField(write_only=True, min_length=8)
    pin = serializers.CharField(write_only=True, min_length=4, max_length=6)

    class Meta:
        model = User
        fields = ['email', 'username', 'phone_number', 'date_of_birth', 'password', 'pin']

    def validate_date_of_birth(self, value):
        from datetime import date
        age = (date.today() - value).days // 365
        if not (16 <= age <= 18):
            raise serializers.ValidationError('Senior signup is only for ages 16-18.')
        return value

    def create(self, validated_data):
        pin = validated_data.pop('pin')
        password = validated_data.pop('password')
        user = User(role=User.Role.SENIOR, **validated_data)
        user.set_password(password)
        user.set_pin(pin)
        user.save()
        return user


class JuniorSignupSerializer(serializers.ModelSerializer):
    """13-15 users — requires parent contact info, creates a ParentInvite."""
    password = serializers.CharField(write_only=True, min_length=8)
    pin = serializers.CharField(write_only=True, min_length=4, max_length=6)
    parent_email = serializers.EmailField(write_only=True, required=False, allow_null=True)
    parent_phone = serializers.CharField(write_only=True, required=False, allow_null=True)

    class Meta:
        model = User
        fields = [
            'email', 'username', 'phone_number', 'date_of_birth',
            'password', 'pin', 'parent_email', 'parent_phone',
        ]

    def validate_date_of_birth(self, value):
        from datetime import date
        age = (date.today() - value).days // 365
        if not (13 <= age <= 15):
            raise serializers.ValidationError('Junior signup is only for ages 13-15.')
        return value

    def validate(self, attrs):
        if not attrs.get('parent_email') and not attrs.get('parent_phone'):
            raise serializers.ValidationError('Provide at least a parent email or phone number.')
        return attrs

    def create(self, validated_data):
        pin = validated_data.pop('pin')
        password = validated_data.pop('password')
        parent_email = validated_data.pop('parent_email', None)
        parent_phone = validated_data.pop('parent_phone', None)

        user = User(role=User.Role.JUNIOR, parent_linked=False, **validated_data)
        user.set_password(password)
        user.set_pin(pin)
        user.save()

        ParentInvite.objects.create(
            child=user, contact_email=parent_email, contact_phone=parent_phone
        )
        # TODO: trigger actual email/SMS delivery here once a notification
        # service exists — for now, invite just sits in the DB with its token.
        return user


class ParentInviteAcceptSerializer(serializers.Serializer):
    """Parent uses the invite token to create their account AND confirm the link, in one step."""
    token = serializers.UUIDField(write_only=True)
    email = serializers.EmailField()
    username = serializers.CharField()
    password = serializers.CharField(write_only=True, min_length=8)

    def validate_token(self, value):
        try:
            invite = ParentInvite.objects.get(token=value)
        except ParentInvite.DoesNotExist:
            raise serializers.ValidationError('Invalid invite token.')
        if not invite.is_valid():
            raise serializers.ValidationError('This invite has expired or was already used.')
        self.invite = invite
        return value

    def create(self, validated_data):
        invite = self.invite
        parent = User.objects.create(
            email=validated_data['email'],
            username=validated_data['username'],
            role=User.Role.PARENT,
        )
        parent.set_password(validated_data['password'])
        parent.save()

        ParentChildLink.objects.create(parent=parent, child=invite.child)
        invite.status = ParentInvite.Status.ACCEPTED
        invite.save()

        invite.child.parent_linked = True
        invite.child.save()

        return parent


class PinLoginSerializer(serializers.Serializer):
    """Quick device-unlock — user already has a valid session, just re-verifying identity via PIN."""
    email = serializers.EmailField()
    pin = serializers.CharField()

    def validate(self, attrs):
        try:
            user = User.objects.get(email=attrs['email'])
        except User.DoesNotExist:
            raise serializers.ValidationError('User not found.')
        if not user.check_pin(attrs['pin']):
            raise serializers.ValidationError('Incorrect PIN.')
        attrs['user'] = user
        return attrs