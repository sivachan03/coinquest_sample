from django.urls import path
from .views import LearnScreenView, CompleteCourseView

urlpatterns = [
    path('screen/', LearnScreenView.as_view(), name='learn-screen'),
    path('courses/<int:course_id>/complete/', CompleteCourseView.as_view(), name='course-complete'),
]