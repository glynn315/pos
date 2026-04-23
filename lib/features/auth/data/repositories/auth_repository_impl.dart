import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<User> login({
    required String email,
    required String password,
    String deviceName = 'flutter_app',
  }) =>
      _remoteDataSource.login(
        email: email,
        password: password,
        deviceName: deviceName,
      );

  @override
  Future<User> pinLogin({
    required String email,
    required String pin,
    String deviceName = 'flutter_app',
  }) =>
      _remoteDataSource.pinLogin(
        email: email,
        pin: pin,
        deviceName: deviceName,
      );

  @override
  Future<void> logout() => _remoteDataSource.logout();

  @override
  Future<User> getMe() => _remoteDataSource.getMe();
}
