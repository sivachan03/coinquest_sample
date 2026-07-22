import 'package:dio/dio.dart';
import 'package:coinquest_app/core/storage/secure_storage.dart';

class ApiClient {
  // Select the appropriate baseUrl based on how you are running the app:
  //
  // Option 1: Physical Android Phone via USB (Run `adb reverse tcp:8000 tcp:8000` in terminal)
  static const String baseUrl = 'http://127.0.0.1:8000/api/';

  // Option 2: Android Studio Emulator
  // static const String baseUrl = 'http://10.0.2.2:8000/api';

  // Option 3: Physical Device over Wi-Fi (Your PC IP address)
  // static const String baseUrl = 'http://10.117.135.13:8000/api';

  static final Dio _dio = Dio(BaseOptions(baseUrl: baseUrl))
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorage.getAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );

  static Dio get instance => _dio;
}
