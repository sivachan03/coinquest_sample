from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import User, ParentInvite, ParentChildLink


@admin.register(User)
class CustomUserAdmin(UserAdmin):
    list_display = ('email', 'username', 'role', 'parent_linked', 'is_active')
    list_filter = ('role', 'parent_linked', 'is_active')
    fieldsets = UserAdmin.fieldsets + (
        ('CoinQuest Info', {'fields': ('role', 'date_of_birth', 'pin_hash', 'parent_linked', 'phone_number')}),
    )


@admin.register(ParentInvite)
class ParentInviteAdmin(admin.ModelAdmin):
    list_display = ('child', 'contact_email', 'contact_phone', 'status', 'created_at', 'expires_at')
    list_filter = ('status',)


@admin.register(ParentChildLink)
class ParentChildLinkAdmin(admin.ModelAdmin):
    list_display = ('parent', 'child', 'created_at')