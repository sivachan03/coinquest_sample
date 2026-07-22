from django.conf import settings
from django.db import models


class GamificationProfile(models.Model):
    """One-to-one with User — holds the running XP/level/streak state."""
    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='gamification')
    xp = models.PositiveIntegerField(default=0)
    level = models.PositiveIntegerField(default=1)
    xp_to_next_level = models.PositiveIntegerField(default=1000)
    current_streak_days = models.PositiveIntegerField(default=0)
    last_streak_date = models.DateField(null=True, blank=True)
    rank_title = models.CharField(max_length=50, default='Money Explorer')  # e.g. "Money Explorer"

    def add_xp(self, amount: int):
        self.xp += amount
        while self.xp >= self.xp_to_next_level:
            self.xp -= self.xp_to_next_level
            self.level += 1
            self.xp_to_next_level = int(self.xp_to_next_level * 1.2)  # scaling curve
        self.save()


class Quest(models.Model):
    """A template quest — e.g. 'Save $50 today'. Not user-specific."""
    class QuestType(models.TextChoices):
        DAILY = 'daily', 'Daily'
        WEEKLY = 'weekly', 'Weekly'
        ONE_TIME = 'one_time', 'One-Time'

    title = models.CharField(max_length=120)
    description = models.TextField()
    quest_type = models.CharField(max_length=10, choices=QuestType.choices)
    xp_reward = models.PositiveIntegerField()
    badge_reward = models.CharField(max_length=60, blank=True, null=True)  # e.g. "Bronze Badge"
    target_amount = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)  # e.g. $50
    is_active = models.BooleanField(default=True)


class UserQuest(models.Model):
    """A quest assigned/attempted by a specific user."""
    class Status(models.TextChoices):
        ACTIVE = 'active', 'Active'
        COMPLETED = 'completed', 'Completed'
        EXPIRED = 'expired', 'Expired'

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='quests')
    quest = models.ForeignKey(Quest, on_delete=models.CASCADE)
    status = models.CharField(max_length=10, choices=Status.choices, default=Status.ACTIVE)
    assigned_at = models.DateTimeField(auto_now_add=True)
    completed_at = models.DateTimeField(null=True, blank=True)