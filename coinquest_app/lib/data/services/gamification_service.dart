import 'package:dio/dio.dart';
import 'api_client.dart';

class GamificationService {
  final Dio _dio = ApiClient.instance;

  Future<Response> getDashboard() => _dio.get('/gamification/dashboard/');

  Future<Response> startQuest(int questId) =>
      _dio.post('/gamification/quests/$questId/start/');
}