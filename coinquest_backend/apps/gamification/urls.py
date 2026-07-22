from django.urls import path
from .views import DashboardView, StartQuestView

urlpatterns = [
    path('dashboard/', DashboardView.as_view(), name='gamification-dashboard'),
    path('quests/<int:quest_id>/start/', StartQuestView.as_view(), name='quest-start'),
]