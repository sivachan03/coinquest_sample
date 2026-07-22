from django.contrib import admin
from .models import GamificationProfile, Quest, UserQuest

admin.site.register(GamificationProfile)
admin.site.register(Quest)
admin.site.register(UserQuest)