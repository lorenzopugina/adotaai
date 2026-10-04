import 'package:flutter/material.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/pet_image.dart';

enum ConfirmationType { interestSent, petRegistered }

class ConfirmationArgs {
  const ConfirmationArgs({
    required this.type,
    required this.petName,
    required this.shelter,
    this.imageUrl,
  });

  final ConfirmationType type;
  final String petName;
  final String shelter;
  final String? imageUrl;
}

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        (ModalRoute.of(context)?.settings.arguments as ConfirmationArgs?) ??
        const ConfirmationArgs(
          type: ConfirmationType.interestSent,
          petName: 'Caramelo',
          shelter: 'ONG Patinhas',
        );

    final isInterest = args.type == ConfirmationType.interestSent;

    final title = isInterest
        ? 'Seu interesse foi enviado!'
        : 'Animal cadastrado!';

    final steps = isInterest
        ? const [
            'O abrigo recebe sua solicitação por e-mail',
            'Um responsável vai analisar seu perfil',
            'Você será contatado pelo WhatsApp ou e-mail em até 5 dias úteis',
          ]
        : const [
            'Nossa equipe revisa o cadastro do animal',
            'O animal aparece na listagem para adotantes',
            'Você recebe um e-mail a cada novo interessado',
          ];

    final bodyStyle = AppText.body(15, color: AppColors.brownSoft, height: 1.6);

    return Scaffold(
      drawer: const AppNavigationDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
          child: Column(
            children: [
              const AppMenuButton(),
              _successIcon(),
              const SizedBox(height: 28),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.display(34),
              ),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(
                  style: bodyStyle,
                  children: isInterest
                      ? [
                          const TextSpan(text: 'O abrigo responsável por '),
                          TextSpan(
                            text: args.petName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.brown,
                            ),
                          ),
                          const TextSpan(
                            text:
                                ' vai analisar seu perfil e entrar em contato em breve. Obrigado por ajudar a dar um novo lar a um animal!',
                          ),
                        ]
                      : [
                          TextSpan(
                            text: args.petName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.brown,
                            ),
                          ),
                          const TextSpan(
                            text:
                                ' foi enviado para análise e logo estará visível para adotantes de todo o Brasil. Obrigado por fazer a diferença!',
                          ),
                        ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _petChip(args),
              const SizedBox(height: 28),
              _nextSteps(steps),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false),
                  child: const Text('Voltar para a tela inicial'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.pets,
                  (route) => route.settings.name == AppRoutes.home,
                ),
                child: const Text('Ver mais animais'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _successIcon() {
    return SizedBox(
      width: 150,
      height: 150,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: AppColors.terracotta.withOpacity(0.10),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 102,
            height: 102,
            decoration: BoxDecoration(
              color: AppColors.terracotta.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
          ),
          const Icon(Icons.pets, size: 52, color: AppColors.terracotta),
          Positioned(
            top: 6,
            right: 4,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.green,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cream, width: 3),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  Widget _petChip(ConfirmationArgs args) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.brown.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 👉 Foto do pet: passe `imageUrl` nos ConfirmationArgs
          PetImage(
            source: args.imageUrl,
            width: 52,
            height: 52,
            borderRadius: BorderRadius.circular(12),
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(args.petName, style: AppText.display(18)),
              Text(
                args.shelter.isEmpty ? 'Abrigo parceiro' : args.shelter,
                style: AppText.body(12.5, color: AppColors.brownSoft),
              ),
            ],
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }

  Widget _nextSteps(List<String> steps) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'O QUE ACONTECE AGORA?',
            style: AppText.body(
              12,
              color: AppColors.terracotta,
              weight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(
                      '${i + 1}.',
                      style: AppText.body(
                        13,
                        color: AppColors.terracotta,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      steps[i],
                      style: AppText.body(
                        13.5,
                        color: AppColors.brownSoft,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
