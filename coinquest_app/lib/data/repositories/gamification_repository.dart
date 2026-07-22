import 'package:dio/dio.dart';
import '../models/gamification_models.dart';
import '../services/gamification_service.dart';

class GamificationRepository {
  final GamificationService _service = GamificationService();

  Future<DashboardModel?> getDashboard() async {
    try {
      final response = await _service.getDashboard();
      return DashboardModel.fromJson(response.data);
    } on DioException {
      return null;
    }
  }

  Future<bool> startQuest(int questId) async {
    try {
      await _service.startQuest(questId);
      return true;
    } on DioException {
      return false;
    }
  }
}