import '../entities/user.dart';

abstract class AuthRepository {
  Future<User> login({
    required String email,
    required String password,
    String deviceName = 'flutter_app',
  });

  Future<User> pinLogin({
    required String email,
    required String pin,
    String deviceName = 'flutter_app',
  });

  Future<void> logout();

  Future<User> getMe();
}
