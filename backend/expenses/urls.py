from django.urls import path, include
from rest_framework.routers import DefaultRouter
from rest_framework_simplejwt.views import TokenRefreshView

from .views import (
    ExpenseViewSet,
    RegisterView,
    UserProfileView,
    EmailLoginView,
    IncomeViewSet,
)

router = DefaultRouter()
router.register('expenses', ExpenseViewSet, basename='expense')
router.register('income', IncomeViewSet, basename='income')

urlpatterns = [
    path('auth/register/', RegisterView.as_view()),
    path('auth/login/', EmailLoginView.as_view()),
    path('auth/refresh/', TokenRefreshView.as_view()),
    path('profile/', UserProfileView.as_view()),
    path('', include(router.urls)),
]