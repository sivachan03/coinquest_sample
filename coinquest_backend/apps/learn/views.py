from rest_framework import permissions
from rest_framework.response import Response
from rest_framework.views import APIView

from .models import Course, UserCourseProgress
from .serializers import CourseSerializer, LearnStatsSerializer


class LearnScreenView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        user = request.user
        # Fetch courses relevant to this user's segment (junior/senior/both)
        segment = 'junior' if user.role == 'junior' else 'senior'
        courses = Course.objects.filter(segment__in=[segment, 'both'])

        courses_data = CourseSerializer(courses, many=True, context={'request': request}).data

        completed_count = UserCourseProgress.objects.filter(
            user=user, status=UserCourseProgress.Status.COMPLETED
        ).count()

        from apps.gamification.models import GamificationProfile
        profile, _ = GamificationProfile.objects.get_or_create(user=user)

        stats = {
            'xp_earned': profile.xp,
            'courses_done': completed_count,
            'streak': profile.current_streak_days,
            'rank_label': 'Top 5%',  # TODO: real leaderboard-percentile calc once `community` app exists
        }

        return Response({
            'courses': courses_data,
            'stats': LearnStatsSerializer(stats).data,
        })


class CompleteCourseView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, course_id):
        course = Course.objects.get(id=course_id)
        progress, _ = UserCourseProgress.objects.get_or_create(user=request.user, course=course)
        progress.status = UserCourseProgress.Status.COMPLETED
        progress.progress_percent = 1.0
        from django.utils import timezone
        progress.completed_at = timezone.now()
        progress.save()

        from apps.gamification.models import GamificationProfile
        profile, _ = GamificationProfile.objects.get_or_create(user=request.user)
        profile.add_xp(course.xp_reward)

        return Response({'status': 'completed', 'xp_awarded': course.xp_reward})