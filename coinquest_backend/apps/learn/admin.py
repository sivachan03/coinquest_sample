from django.contrib import admin
from .models import Course, UserCourseProgress

admin.site.register(Course)
admin.site.register(UserCourseProgress)