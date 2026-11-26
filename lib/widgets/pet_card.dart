import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../models/app_user.dart';
import '../models/pet.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import 'pet_image.dart';

Color _statusColor(PetStatus s) =>
    s == PetStatus.available ? AppColors.green : AppColors.amber;

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});
  final PetStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: _statusColor(status),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        status.label,
        style: AppText.body(12, color: Colors.white, weight: FontWeight.w800),
      ),
    );
  }
}

class SizeTag extends StatelessWidget {
  const SizeTag(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(label, style: AppText.body(12, weight: FontWeight.w700)),
    );
  }
}

/// Ação do botão "Quero adotar":
/// visitante -> tela de login (como adotante) | adotante -> formulário.
void _adopt(BuildContext context, AppUser? user, Pet pet) {
  if (user == null) {
    Navigator.of(context)
        .pushNamed(AppRoutes.auth, arguments: AuthRole.adopter);
  } else {
    Navigator.of(context).pushNamed(AppRoutes.interest, arguments: pet);
  }
}

String _adoptLabel(Pet pet, bool canAdopt) {
  if (pet.status != PetStatus.available) return 'Em processo';
  return canAdopt ? 'Quero adotar' : 'Indisponível para abrigos';
}

/// Card de animal (usado na Home e na Listagem).
class PetCard extends StatelessWidget {
  const PetCard({super.key, required this.pet});
  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final available = pet.status == PetStatus.available;
    final canAdopt = user?.role != AuthRole.shelter;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.brown.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => showPetDetails(context, pet),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.15,
                  child: PetImage(
                    source: pet.photo,
                    emoji: pet.type.emoji,
                    label: pet.photo == null ? 'Sem foto' : null,
                    iconSize: 56,
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: StatusBadge(status: pet.status),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(pet.name, style: AppText.display(22))),
                    SizeTag(pet.size.label),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${pet.breed} · ${pet.age} · ${pet.shelter}',
                  style: AppText.body(14, color: AppColors.brownSoft),
                ),
                if (pet.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    pet.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      12.5,
                      color: AppColors.brownSoft,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: available && canAdopt
                        ? () => _adopt(context, user, pet)
                        : null,
                    style: ElevatedButton.styleFrom(
                      disabledBackgroundColor: AppColors.sand,
                      disabledForegroundColor: AppColors.brown,
                    ),
                    child: Text(_adoptLabel(pet, canAdopt)),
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

/// BottomSheet com os detalhes do animal.
void showPetDetails(BuildContext context, Pet pet) {
  final user = context.read<AuthBloc>().state.user;
  final available = pet.status == PetStatus.available;
  final canAdopt = user?.role != AuthRole.shelter;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cream,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 200,
                child: PetImage(
                  source: pet.photo,
                  emoji: pet.type.emoji,
                  borderRadius: BorderRadius.circular(20),
                  iconSize: 56,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text(pet.name, style: AppText.display(26))),
                  StatusBadge(status: pet.status),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${pet.type.label} · ${pet.breed} · ${pet.age}',
                style: AppText.body(14, color: AppColors.brownSoft),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizeTag('Porte ${pet.size.label.toLowerCase()}'),
                  if (pet.weight != null) SizeTag('${pet.weight} kg'),
                  if (pet.vaccinated) const SizeTag('Vacinado'),
                  if (pet.neutered) const SizeTag('Castrado'),
                  SizeTag(pet.shelter),
                ],
              ),
              if (pet.description.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(
                  pet.description,
                  style: AppText.body(
                    14,
                    height: 1.5,
                    color: AppColors.brownSoft,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: available && canAdopt
                      ? () {
                          Navigator.of(ctx).pop();
                          _adopt(context, user, pet);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    disabledBackgroundColor: AppColors.sand,
                    disabledForegroundColor: AppColors.brown,
                  ),
                  child: Text(_adoptLabel(pet, canAdopt)),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
