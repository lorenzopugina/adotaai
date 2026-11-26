import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/app_exception.dart';
import '../data/auth_provider.dart';
import '../models/app_user.dart';

// ---------------- EVENTOS (o que a tela pede) ----------------
sealed class AuthEvent {
  const AuthEvent();
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested(this.email, this.password);
  final String email;
  final String password;
}

class AuthSignUpRequested extends AuthEvent {
  const AuthSignUpRequested(this.user, this.password);
  final AppUser user;
  final String password;
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

// ---------------- ESTADO (o que a tela mostra) ----------------
class AuthState {
  const AuthState({
    this.user,
    this.checking = false,
    this.loading = false,
    this.error,
  });

  final AppUser? user; // null = visitante (deslogado)
  final bool checking; // verificando sessão salva ao abrir o app
  final bool loading; // login/cadastro em andamento
  final String? error;

  bool get isLoggedIn => user != null;
}

// ---------------- BLOC ----------------
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._provider) : super(const AuthState(checking: true)) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginRequested>(_onLogin);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthLogoutRequested>(_onLogout);
  }

  final AuthProvider _provider;

  Future<void> _onStarted(AuthStarted e, Emitter<AuthState> emit) async {
    try {
      emit(AuthState(user: await _provider.currentUser()));
    } catch (_) {
      emit(const AuthState());
    }
  }

  Future<void> _onLogin(AuthLoginRequested e, Emitter<AuthState> emit) async {
    emit(const AuthState(loading: true));
    try {
      emit(AuthState(user: await _provider.signIn(e.email, e.password)));
    } catch (err) {
      emit(AuthState(error: errorMessage(err)));
    }
  }

  Future<void> _onSignUp(AuthSignUpRequested e, Emitter<AuthState> emit) async {
    emit(const AuthState(loading: true));
    try {
      emit(AuthState(user: await _provider.signUp(e.user, e.password)));
    } catch (err) {
      emit(AuthState(error: errorMessage(err)));
    }
  }

  Future<void> _onLogout(AuthLogoutRequested e, Emitter<AuthState> emit) async {
    await _provider.signOut();
    emit(const AuthState());
  }
}
