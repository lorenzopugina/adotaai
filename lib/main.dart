import 'package:flutter/material.dart';
import 'routes.dart';
import 'screens/adoption_interest_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/home_screen.dart';
import 'screens/pets_list_screen.dart';
import 'screens/register_pet_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const AdotaAiApp());

class AdotaAiApp extends StatelessWidget {
  const AdotaAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Adota Aí',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.auth: (_) => const AuthScreen(),
        AppRoutes.registerPet: (_) => const RegisterPetScreen(),
        AppRoutes.interest: (_) => const AdoptionInterestScreen(),
        AppRoutes.pets: (_) => const PetsListScreen(),
        AppRoutes.confirmation: (_) => const ConfirmationScreen(),
      },
    );
  }
}
