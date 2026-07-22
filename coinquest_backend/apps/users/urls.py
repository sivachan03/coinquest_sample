from django.urls import path
from rest_framework_simplejwt.views import TokenObtainPairView, TokenRefreshView
from .views import SeniorSignupView, JuniorSignupView, ParentInviteAcceptView, PinLoginView
from .views import CustomTokenObtainPairView  # import this

urlpatterns = [
    path('signup/senior/', SeniorSignupView.as_view(), name='signup-senior'),
    path('signup/junior/', JuniorSignupView.as_view(), name='signup-junior'),
    path('parent-invite/accept/', ParentInviteAcceptView.as_view(), name='parent-invite-accept'),

    # path('login/', TokenObtainPairView.as_view(), name='login'),  
    path('login/', CustomTokenObtainPairView.as_view(), name='login'),
        # email + password
    path('login/refresh/', TokenRefreshView.as_view(), name='login-refresh'),
    path('login/pin/', PinLoginView.as_view(), name='login-pin'),
]