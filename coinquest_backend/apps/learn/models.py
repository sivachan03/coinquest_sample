from django.conf import settings
from django.db import models


class Course(models.Model):
    class Segment(models.TextChoices):
        JUNIOR = 'junior', 'Junior'
        SENIOR = 'senior', 'Senior'
        BOTH = 'both', 'Both'

    class Status(models.TextChoices):
        # These map directly to your CourseStatus enum in learn_earn_screen.dart
        LOCKED = 'locked', 'Locked'
        AVAILABLE = 'available', 'Available'
        REFERENCE = 'reference', 'Reference'

    title = models.CharField(max_length=120)
    description = models.TextField()
    xp_reward = models.PositiveIntegerField(default=0)
    segment = models.CharField(max_length=10, choices=Segment.choices, default=Segment.BOTH)
    order = models.PositiveIntegerField(default=0)  # controls display order in the list
    # A course can require a prior course to be completed first — powers the "locked" state
    prerequisite = models.ForeignKey(
        'self', on_delete=models.SET_NULL, null=True, blank=True, related_name='unlocks'
    )
    icon_name = models.CharField(max_length=60, default='menu_book_rounded')  # Flutter Icons name, kept as string

    class Meta:
        ordering = ['order']


class UserCourseProgress(models.Model):
    class Status(models.TextChoices):
        IN_PROGRESS = 'in_progress', 'In Progress'
        NEXT_UP = 'next_up', 'Next Up'
        COMPLETED = 'completed', 'Completed'

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='course_progress')
    course = models.ForeignKey(Course, on_delete=models.CASCADE)
    status = models.CharField(max_length=15, choices=Status.choices, default=Status.NEXT_UP)
    progress_percent = models.FloatField(default=0.0)  # 0.0 to 1.0, matches your progress bar
    completed_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        unique_together = ('user', 'course')