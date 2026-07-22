import uuid
from datetime import timedelta

from django.contrib.auth.models import AbstractUser
from django.core.validators import RegexValidator
from django.db import models
from django.utils import timezone


class User(AbstractUser):
    class Role(models.TextChoices):
        JUNIOR = 'junior', 'Junior (13-15)'
        SENIOR = 'senior', 'Senior (16-18)'
        PARENT = 'parent', 'Parent'

    email = models.EmailField(unique=True)
    phone_regex = RegexValidator(regex=r'^\+?\d{9,15}$', message='Enter a valid phone number.')
    phone_number = models.CharField(
        validators=[phone_regex], max_length=17, blank=True, null=True, unique=True
    )

    role = models.CharField(max_length=10, choices=Role.choices)
    date_of_birth = models.DateField(null=True, blank=True)
    pin_hash = models.CharField(max_length=128, blank=True, null=True)
    parent_linked = models.BooleanField(default=False)

    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS = ['username']

    def set_pin(self, raw_pin: str):
        from django.contrib.auth.hashers import make_password
        self.pin_hash = make_password(raw_pin)

    def check_pin(self, raw_pin: str) -> bool:
        from django.contrib.auth.hashers import check_password
        return check_password(raw_pin, self.pin_hash or '')

    @property
    def age(self):
        if not self.date_of_birth:
            return None
        today = timezone.now().date()
        return today.year - self.date_of_birth.year - (
            (today.month, today.day) < (self.date_of_birth.month, self.date_of_birth.day)
        )


class ParentInvite(models.Model):
    class Status(models.TextChoices):
        PENDING = 'pending', 'Pending'
        ACCEPTED = 'accepted', 'Accepted'
        EXPIRED = 'expired', 'Expired'

    child = models.ForeignKey(User, on_delete=models.CASCADE, related_name='parent_invites')
    contact_email = models.EmailField(blank=True, null=True)
    contact_phone = models.CharField(max_length=17, blank=True, null=True)
    token = models.UUIDField(default=uuid.uuid4, unique=True, editable=False)
    status = models.CharField(max_length=10, choices=Status.choices, default=Status.PENDING)
    created_at = models.DateTimeField(auto_now_add=True)
    expires_at = models.DateTimeField()

    def save(self, *args, **kwargs):
        if not self.expires_at:
            self.expires_at = timezone.now() + timedelta(days=7)
        super().save(*args, **kwargs)

    def is_valid(self):
        return self.status == self.Status.PENDING and timezone.now() < self.expires_at


class ParentChildLink(models.Model):
    parent = models.ForeignKey(
        User, on_delete=models.CASCADE, related_name='linked_children',
        limit_choices_to={'role': User.Role.PARENT},
    )
    child = models.OneToOneField(
        User, on_delete=models.CASCADE, related_name='parent_link',
        limit_choices_to={'role': User.Role.JUNIOR},
    )
    created_at = models.DateTimeField(auto_now_add=True)