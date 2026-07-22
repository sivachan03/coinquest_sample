from rest_framework import serializers
from .models import Course, UserCourseProgress


class CourseSerializer(serializers.ModelSerializer):
    status = serializers.SerializerMethodField()
    progress = serializers.SerializerMethodField()

    class Meta:
        model = Course
        fields = ['id', 'title', 'description', 'xp_reward', 'icon_name', 'status', 'progress']

    def get_status(self, course):
        user = self.context['request'].user
        progress = UserCourseProgress.objects.filter(user=user, course=course).first()

        if progress and progress.status == UserCourseProgress.Status.COMPLETED:
            return 'completed'
        if course.prerequisite:
            prereq_done = UserCourseProgress.objects.filter(
                user=user, course=course.prerequisite, status=UserCourseProgress.Status.COMPLETED
            ).exists()
            if not prereq_done:
                return 'locked'
        if progress and progress.status == UserCourseProgress.Status.IN_PROGRESS:
            return 'in_progress'
        return 'next_up'

    def get_progress(self, course):
        user = self.context['request'].user
        progress = UserCourseProgress.objects.filter(user=user, course=course).first()
        return progress.progress_percent if progress else 0.0


class LearnStatsSerializer(serializers.Serializer):
    """Powers the 4 stat boxes at top: XP Earned, Courses Done, Streak, Rank."""
    xp_earned = serializers.IntegerField()
    courses_done = serializers.IntegerField()
    streak = serializers.IntegerField()
    rank_label = serializers.CharField()