import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'bloc/auth_bloc.dart';
import 'bloc/interest_bloc.dart';
import 'bloc/pets_bloc.dart';
import 'data/auth_provider.dart';
import 'data/interest_provider.dart';
import 'data/pet_provider.dart';
import 'firebase_options.dart';
import 'models/app_user.dart';
import 'routes.dart';
import 'screens/account_screen.dart';
import 'screens/adoption_interest_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/home_screen.dart';
import 'screens/pets_list_screen.dart';
import 'screens/register_pet_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/auth_guard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    runApp(_SetupErrorApp(error: '$e'));
    return;
  }
  runApp(const AdotaAiApp());
}

/// ARQUITETURA EM 3 CAMADAS
///   Interface Gráfica : screens/ + widgets/ + theme/
///   Bloc              : bloc/   (eventos, estados e regras)
///   Data Provider     : data/   (único lugar que fala com o Firebase)
class AdotaAiApp extends StatelessWidget {
  const AdotaAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      // Camada Data Provider (criada uma única vez)
      providers: [
        RepositoryProvider(create: (_) => AuthProvider()),
        RepositoryProvider(create: (_) => PetProvider()),
        RepositoryProvider(create: (_) => InterestProvider()),
      ],
      // Camada Bloc (recebe os providers)
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (c) =>
                AuthBloc(c.read<AuthProvider>())..add(const AuthStarted()),
          ),
          BlocProvider(
            create: (c) =>
                PetsBloc(c.read<PetProvider>())..add(const PetsStarted()),
          ),
          BlocProvider(create: (c) => InterestBloc(c.read<InterestProvider>())),
        ],
        // Quando o usuário loga/desloga, troca o que a lista de interesses ouve.
        child: BlocListener<AuthBloc, AuthState>(
          listenWhen: (prev, curr) => prev.user?.uid != curr.user?.uid,
          listener: (context, state) => context.read<InterestBloc>().add(
            InterestWatchRequested(state.user),
          ),
          // Camada de Interface Gráfica
          child: MaterialApp(
            title: 'Adota Aí',
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            initialRoute: AppRoutes.home,
            routes: {
              // ---- públicas ----
              AppRoutes.home: (_) => const HomeScreen(),
              AppRoutes.auth: (_) => const AuthScreen(),
              AppRoutes.pets: (_) => const PetsListScreen(),
              AppRoutes.confirmation: (_) => const ConfirmationScreen(),
              // ---- privadas (exigem login) ----
              AppRoutes.registerPet: (_) => const AuthGuard(
                role: AuthRole.shelter,
                child: RegisterPetScreen(),
              ),
              AppRoutes.interest: (_) => const AuthGuard(
                role: AuthRole.adopter,
                child: AdoptionInterestScreen(),
              ),
              AppRoutes.account: (_) => const AuthGuard(child: AccountScreen()),
            },
          ),
        ),
      ),
    );
  }
}

/// Aparece só se o Firebase não estiver configurado.
class _SetupErrorApp extends StatelessWidget {
  const _SetupErrorApp({required this.error});
  final String error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.settings_suggest_outlined, size: 56),
                const SizedBox(height: 16),
                const Text(
                  'Firebase não configurado',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Rode `flutterfire configure` na pasta do projeto e abra o app de novo.\n'
                  'Passo a passo: README_SETUP.md',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(error, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
