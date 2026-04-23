import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/services/auth_storage_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repository;
  final AuthStorageService _authStorage;

  AuthCubit(this._repository, this._authStorage) : super(const AuthInitial());

  Future<void> checkAuthStatus() async {
    final hasToken = await _authStorage.hasTokens();
    if (!hasToken) {
      emit(const AuthUnauthenticated());
      return;
    }
    try {
      final user = await _repository.getMe();
      emit(AuthAuthenticated(user));
    } catch (_) {
      await _authStorage.clearAll();
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> login({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.login(email: email, password: password);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> pinLogin({required String pin}) async {
    final email = await _authStorage.getUserEmail();
    if (email == null) {
      emit(const AuthError('Please sign in with email first to enable PIN login.'));
      return;
    }
    emit(const AuthLoading());
    try {
      final user = await _repository.pinLogin(email: email, pin: pin);
      emit(AuthAuthenticated(user));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    emit(const AuthUnauthenticated());
  }
}
