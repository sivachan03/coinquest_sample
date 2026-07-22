from rest_framework import serializers
from .models import GamificationProfile, Quest, UserQuest


class GamificationProfileSerializer(serializers.ModelSerializer):
    class Meta:
        model = GamificationProfile
        fields = ['xp', 'level', 'xp_to_next_level', 'current_streak_days', 'rank_title']


class QuestSerializer(serializers.ModelSerializer):
    class Meta:
        model = Quest
        fields = ['id', 'title', 'description', 'quest_type', 'xp_reward', 'badge_reward', 'target_amount']


class UserQuestSerializer(serializers.ModelSerializer):
    quest = QuestSerializer(read_only=True)

    class Meta:
        model = UserQuest
        fields = ['id', 'quest', 'status', 'assigned_at', 'completed_at']


class DashboardSerializer(serializers.Serializer):
    """
    Single combined payload matching your Junior Dashboard screen exactly —
    XP/level card + active quest in one response, so the Flutter screen
    makes ONE API call instead of three separate ones.
    """
    profile = GamificationProfileSerializer()
    active_quest = UserQuestSerializer(allow_null=True)