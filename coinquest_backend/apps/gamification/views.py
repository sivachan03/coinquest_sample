from rest_framework import permissions
from rest_framework.response import Response
from rest_framework.views import APIView

from .models import GamificationProfile, UserQuest
from .serializers import DashboardSerializer, UserQuestSerializer


class DashboardView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def get(self, request):
        profile, _ = GamificationProfile.objects.get_or_create(user=request.user)
        active_quest = UserQuest.objects.filter(
            user=request.user, status=UserQuest.Status.ACTIVE
        ).select_related('quest').first()

        data = {'profile': profile, 'active_quest': active_quest}
        serializer = DashboardSerializer(data)
        return Response(serializer.data)


class StartQuestView(APIView):
    permission_classes = [permissions.IsAuthenticated]

    def post(self, request, quest_id):
        try:
            user_quest = UserQuest.objects.get(
                id=quest_id, user=request.user, status=UserQuest.Status.ACTIVE
            )
        except UserQuest.DoesNotExist:
            return Response({'error': 'Quest not found or already completed.'}, status=404)

        from django.utils import timezone
        user_quest.status = UserQuest.Status.COMPLETED
        user_quest.completed_at = timezone.now()
        user_quest.save()

        profile, _ = GamificationProfile.objects.get_or_create(user=request.user)
        profile.add_xp(user_quest.quest.xp_reward)

        return Response(UserQuestSerializer(user_quest).data)