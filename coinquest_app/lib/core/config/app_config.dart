/// Central switch for prototype vs real-backend mode.
///
/// Prototype/demo mode: set to true → no network calls, everything
/// fake-succeeds instantly using dummy data. Great for showing a
/// working app to non-technical people (like "sir") without needing
/// the Django backend running.
///
/// Real mode: set to false → all repositories hit the actual API
/// via AuthService / ApiClient as before.
///
/// To bring the backend back later: change this one flag to false.
/// Nothing else in the UI layer needs to change.
class AppConfig {
  AppConfig._();

  static const bool useMockBackend = true;
}
