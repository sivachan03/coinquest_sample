import 'package:dio/dio.dart';
import 'package:coinquest_app/core/config/app_config.dart';
import '../models/gamification_models.dart';
import '../services/gamification_service.dart';

class GamificationRepository {
  final GamificationService _service = GamificationService();

  Future<DashboardModel?> getDashboard() async {
    if (AppConfig.useMockBackend) {
      return _mockDashboard();
    }

    try {
      final response = await _service.getDashboard();
      return DashboardModel.fromJson(response.data);
    } on DioException {
      return null;
    }
  }

  Future<bool> startQuest(int questId) async {
    if (AppConfig.useMockBackend) {
      return _mockStartQuest(questId);
    }

    try {
      await _service.startQuest(questId);
      return true;
    } on DioException {
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════
  // MOCK / PROTOTYPE MODE — no network calls at all.
  // Delete this whole section (and the AppConfig checks above)
  // once the real backend is wired back in.
  // ═══════════════════════════════════════════════════════

  // Mutable in-memory state so "Start Quest" visibly changes things
  // (XP goes up, quest disappears) without needing a real backend.
  int _mockXp = 240;
  int _mockLevel = 3;
  final int _mockXpToNextLevel = 500;
  int _mockStreakDays = 4;
  bool _mockQuestActive = true;

  Future<DashboardModel> _mockDashboard() async {
    await Future.delayed(const Duration(milliseconds: 500)); // feels real

    return DashboardModel(
      profile: GamificationProfileModel(
        xp: _mockXp,
        level: _mockLevel,
        xpToNextLevel: _mockXpToNextLevel,
        currentStreakDays: _mockStreakDays,
        rankTitle: 'Savings Squire',
      ),
      activeQuest: _mockQuestActive
          ? ActiveQuestModel(
              id: 1,
              title: 'Save ₹500 this week',
              description:
                  'Put aside ₹500 into your vault before Sunday to earn bonus XP and a shiny badge.',
              xpReward: 50,
              badgeReward: 'Weekly Saver',
            )
          : null,
    );
  }

  Future<bool> _mockStartQuest(int questId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    // Simulate completing the quest: award XP, clear it from the dashboard.
    _mockXp += 50;
    if (_mockXp >= _mockXpToNextLevel) {
      _mockXp -= _mockXpToNextLevel;
      _mockLevel += 1;
    }
    _mockQuestActive = false;

    return true;
  }
}
