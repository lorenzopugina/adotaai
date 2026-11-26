import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/pets_bloc.dart';
import '../models/app_user.dart';
import '../models/pet.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/pet_card.dart';
import '../widgets/pet_image.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdotaAppBar(),
      drawer: const AppNavigationDrawer(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            _Hero(),
            _Stats(),
            _ShelterCta(),
            _Featured(),
            _HowItWorks(),
            _Footer(),
          ],
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final canAdopt = user?.role != AuthRole.shelter;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.terracotta.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.pets, size: 14, color: AppColors.terracotta),
                const SizedBox(width: 8),
                Text(
                  'Adoção responsável',
                  style: AppText.body(
                    13,
                    color: AppColors.terracotta,
                    weight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text.rich(
            TextSpan(
              style: AppText.display(46, height: 1.05),
              children: const [
                TextSpan(text: 'Encontre seu\n'),
                TextSpan(
                  text: 'novo melhor\n',
                  style: TextStyle(color: AppColors.terracotta),
                ),
                TextSpan(text: 'amigo'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Conectamos quem quer adotar a abrigos e ONGs parceiros. '
            'Cada animal aqui espera por um lar amoroso — e talvez esse lar seja o seu.',
            style: AppText.body(16.5, color: AppColors.brownSoft, height: 1.55),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.pets),
                child: const Text('Ver todos os animais'),
              ),
              OutlinedButton(
                // visitante -> login | adotante -> lista de disponíveis
                onPressed: canAdopt
                    ? () => user == null
                          ? Navigator.of(context).pushNamed(
                              AppRoutes.auth,
                              arguments: AuthRole.adopter,
                            )
                          : Navigator.of(context).pushNamed(
                              AppRoutes.pets,
                              arguments: PetStatus.available,
                            )
                    : null,
                child: Text(
                  canAdopt ? 'Quero adotar' : 'Indisponível para abrigos',
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const AspectRatio(
            aspectRatio: 1.05,
            child: PetImage(
              source: 'assets/images/hero.jpg',
              borderRadius: BorderRadius.all(Radius.circular(28)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Números REAIS, calculados a partir dos animais do Firestore.
class _Stats extends StatelessWidget {
  const _Stats();

  Widget _item(String value, String label) => Expanded(
    child: Column(
      children: [
        Text(value, style: AppText.display(30, color: AppColors.terracotta)),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.body(12, color: AppColors.sand),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final pets = context.watch<PetsBloc>().state.pets;
    final available = pets.where((p) => p.status == PetStatus.available).length;
    final inProcess = pets.where((p) => p.status == PetStatus.inProcess).length;

    return Container(
      width: double.infinity,
      color: AppColors.brown,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _item('$available', 'Animais disponíveis'),
          _item('$inProcess', 'Em processo de adoção'),
          _item('${pets.length}', 'Animais cadastrados'),
        ],
      ),
    );
  }
}

class _ShelterCta extends StatelessWidget {
  const _ShelterCta();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final canRegister = user?.role != AuthRole.adopter;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        decoration: BoxDecoration(
          color: AppColors.brown,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          children: [
            Text(
              'PARA ABRIGOS E ONGS',
              style: AppText.body(
                12,
                color: AppColors.terracotta,
                weight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tem um animal esperando por um lar?',
              textAlign: TextAlign.center,
              style: AppText.display(24, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              'Cadastre o animal gratuitamente e conecte-o a potenciais adotantes de todo o Brasil.',
              textAlign: TextAlign.center,
              style: AppText.body(13.5, color: AppColors.sand, height: 1.5),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              // visitante -> login (como abrigo) | abrigo -> cadastro
              onPressed: canRegister
                  ? () => user == null
                        ? Navigator.of(context).pushNamed(
                            AppRoutes.auth,
                            arguments: AuthRole.shelter,
                          )
                        : Navigator.of(context).pushNamed(AppRoutes.registerPet)
                  : null,
              child: Text(
                canRegister
                    ? 'Cadastrar animal para adoção'
                    : 'Indisponível para adotantes',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Featured extends StatelessWidget {
  const _Featured();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PetsBloc>().state;
    // Animais marcados como "destaque" aparecem primeiro.
    final featured = [
      ...state.pets.where((p) => p.highlight),
      ...state.pets.where((p) => !p.highlight),
    ].take(3).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DESTAQUES',
            style: AppText.body(
              12,
              color: AppColors.terracotta,
              weight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text('Pets esperando por você', style: AppText.display(30)),
          const SizedBox(height: 20),
          if (state.loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (featured.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                state.error ?? 'Ainda não há animais cadastrados. Quando um abrigo cadastrar, eles aparecem aqui.',
                style: AppText.body(14, color: AppColors.brownSoft),
              ),
            )
          else
            for (final pet in featured) PetCard(pet: pet),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.pets),
              child: const Text('Ver todos os animais'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  Widget _step(int n, String title, String desc) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.terracotta,
            shape: BoxShape.circle,
          ),
          child: Text('$n', style: AppText.display(16, color: Colors.white)),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.body(16, weight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(
                desc,
                style: AppText.body(
                  13.5,
                  color: AppColors.brownSoft,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.sand,
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Como funciona', style: AppText.display(28)),
          const SizedBox(height: 22),
          _step(
            1,
            'Navegue livremente',
            'Veja os animais disponíveis sem precisar criar conta.',
          ),
          _step(
            2,
            'Demonstre interesse',
            'Preencha seus dados e conte por que quer adotar.',
          ),
          _step(
            3,
            'O abrigo entra em contato',
            'A organização analisa seu perfil e fala com você.',
          ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.brownDark,
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.pets, size: 16, color: AppColors.terracotta),
          const SizedBox(width: 8),
          Text(
            'Adota Aí - 2026',
            style: AppText.body(13, color: AppColors.sand),
          ),
        ],
      ),
    );
  }
}
