import 'package:dio/dio.dart';
import 'api_client.dart';

class AuthService {
  final Dio _dio = ApiClient.instance;

  Future<Response> signupSenior(Map<String, dynamic> data) =>
      _dio.post('/users/signup/senior/', data: data);

  Future<Response> signupJunior(Map<String, dynamic> data) =>
      _dio.post('/users/signup/junior/', data: data);

  Future<Response> login({required String email, required String password}) =>
      _dio.post('/users/login/', data: {'email': email, 'password': password});

  Future<Response> loginPin({required String email, required String pin}) =>
      _dio.post('/users/login/pin/', data: {'email': email, 'pin': pin});
}
