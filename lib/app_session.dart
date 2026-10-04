import 'package:flutter/material.dart';
import 'routes.dart';

class AppSession extends ChangeNotifier {
  AuthRole? _role;

  AuthRole? get role => _role;
  bool get isLoggedIn => _role != null;

  void login(AuthRole role) {
    _role = role;
    notifyListeners();
  }

  void logout() {
    _role = null;
    notifyListeners();
  }
}

class AppSessionScope extends InheritedNotifier<AppSession> {
  const AppSessionScope({
    super.key,
    required AppSession session,
    required super.child,
  }) : super(notifier: session);

  static AppSession of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppSessionScope>();
    if (scope == null || scope.notifier == null) {
      throw StateError('AppSessionScope is missing above this context');
    }
    return scope.notifier!;
  }
}
