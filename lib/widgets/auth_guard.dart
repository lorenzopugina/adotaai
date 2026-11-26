import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../models/app_user.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Protege as TELAS PRIVADAS: só mostra o conteúdo se houver usuário
/// autenticado (e, opcionalmente, com o perfil [role] exigido).
class AuthGuard extends StatelessWidget {
  const AuthGuard({super.key, required this.child, this.role});

  final Widget child;
  final AuthRole? role;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.checking) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final user = state.user;
        if (user == null) {
          return _Blocked(
            icon: Icons.lock_outline,
            title: 'Área restrita',
            text: 'Entre na sua conta para acessar esta tela.',
            action: 'Entrar',
            onAction: () =>
                Navigator.of(context)
                    .pushNamed(AppRoutes.auth, arguments: role),
          );
        }
        if (role != null && user.role != role) {
          return _Blocked(
            icon: Icons.block,
            title: 'Acesso indisponível',
            text: role == AuthRole.shelter
                ? 'Esta área é exclusiva para abrigos e ONGs.'
                : 'Esta área é exclusiva para adotantes.',
            action: 'Voltar ao início',
            onAction: () =>
                Navigator.of(context)
                    .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false),
          );
        }
        return child;
      },
    );
  }
}

class _Blocked extends StatelessWidget {
  const _Blocked({
    required this.icon,
    required this.title,
    required this.text,
    required this.action,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String text;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdotaAppBar(),
      drawer: const AppNavigationDrawer(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: AppColors.terracotta),
              const SizedBox(height: 16),
              Text(title, style: AppText.display(26)),
              const SizedBox(height: 8),
              Text(
                text,
                textAlign: TextAlign.center,
                style: AppText.body(14.5, color: AppColors.brownSoft),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: onAction, child: Text(action)),
            ],
          ),
        ),
      ),
    );
  }
}
