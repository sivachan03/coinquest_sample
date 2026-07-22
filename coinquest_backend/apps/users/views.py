from rest_framework import generics, status, permissions
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer
from rest_framework_simplejwt.views import TokenObtainPairView

from .serializers import (
    SeniorSignupSerializer,
    JuniorSignupSerializer,
    ParentInviteAcceptSerializer,
    PinLoginSerializer,
)


def _tokens_for_user(user):
    refresh = RefreshToken.for_user(user)
    return {'access': str(refresh.access_token), 'refresh': str(refresh)}


class SeniorSignupView(generics.CreateAPIView):
    serializer_class = SeniorSignupSerializer
    permission_classes = [permissions.AllowAny]

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()
        return Response(
            {'user_id': user.id, 'role': user.role, 'tokens': _tokens_for_user(user)},
            status=status.HTTP_201_CREATED,
        )


class JuniorSignupView(generics.CreateAPIView):
    serializer_class = JuniorSignupSerializer
    permission_classes = [permissions.AllowAny]

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()
        return Response(
            {
                'user_id': user.id,
                'role': user.role,
                'parent_linked': user.parent_linked,
                'tokens': _tokens_for_user(user),
            },
            status=status.HTTP_201_CREATED,
        )


class ParentInviteAcceptView(generics.CreateAPIView):
    serializer_class = ParentInviteAcceptSerializer
    permission_classes = [permissions.AllowAny]

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        parent = serializer.save()
        return Response(
            {'user_id': parent.id, 'role': parent.role, 'tokens': _tokens_for_user(parent)},
            status=status.HTTP_201_CREATED,
        )


class PinLoginView(APIView):
    permission_classes = [permissions.AllowAny]

    def post(self, request):
        serializer = PinLoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.validated_data['user']
        return Response({'user_id': user.id, 'role': user.role, 'tokens': _tokens_for_user(user)})


class CustomTokenObtainPairSerializer(TokenObtainPairSerializer):
    def validate(self, attrs):
        data = super().validate(attrs)
        data['role'] = self.user.role
        return data

class CustomTokenObtainPairView(TokenObtainPairView):
    serializer_class = CustomTokenObtainPairSerializer