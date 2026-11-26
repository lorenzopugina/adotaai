import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/interest_bloc.dart';
import '../bloc/pets_bloc.dart';
import '../models/app_user.dart';
import '../models/interest.dart';
import '../models/pet.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/pet_card.dart';
import '../widgets/pet_image.dart';

/// TELA PRIVADA. O conteúdo muda conforme quem está logado:
///  - Abrigo/ONG: "Meus animais" (editar / status / excluir) e
///    "Interesses recebidos".
///  - Adotante: "Meus interesses" (cancelar).
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, auth) {
        final user = auth.user;
        if (user == null) return const Scaffold(body: SizedBox.shrink());
        return Scaffold(
          appBar: const AdotaAppBar(),
          drawer: const AppNavigationDrawer(),
          body: user.isShelter
              ? _ShelterBody(user: user)
              : _AdopterBody(user: user),
        );
      },
    );
  }
}

// ======================= cabeçalho =======================

class _AccountHeader extends StatelessWidget {
  const _AccountHeader({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.sand,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              user.isShelter ? Icons.apartment_outlined : Icons.person_outline,
              color: AppColors.terracotta,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.displayName, style: AppText.display(20)),
                Text(
                  user.email,
                  style: AppText.body(12.5, color: AppColors.brownSoft),
                ),
                const SizedBox(height: 6),
                SizeTag(user.isShelter ? 'Abrigo / ONG' : 'Adotante'),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () => appLogout(context),
          ),
        ],
      ),
    );
  }
}

Widget _emptyBox(String title, String text, {Widget? action}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
  child: Column(
    children: [
      Icon(Icons.pets, size: 44, color: AppColors.terracotta.withOpacity(0.4)),
      const SizedBox(height: 12),
      Text(title, style: AppText.display(20), textAlign: TextAlign.center),
      const SizedBox(height: 6),
      Text(
        text,
        textAlign: TextAlign.center,
        style: AppText.body(14, color: AppColors.brownSoft),
      ),
      if (action != null) ...[const SizedBox(height: 16), action],
    ],
  ),
);

// ======================= ABRIGO / ONG =======================

class _ShelterBody extends StatelessWidget {
  const _ShelterBody({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PetsBloc, PetsState>(
      listenWhen: (prev, curr) => prev.op != curr.op,
      listener: (context, state) {
        // só reage se esta tela for a visível (a de cadastro também ouve)
        if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
        if (state.op == PetsOp.deleted) {
          showAppSnack(context, 'Animal excluído');
        } else if (state.op == PetsOp.updated) {
          showAppSnack(context, 'Status atualizado');
        } else if (state.op == PetsOp.failed) {
          showAppSnack(context, state.error ?? 'Algo deu errado.');
        }
      },
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            _AccountHeader(user: user),
            TabBar(
              labelColor: AppColors.terracotta,
              unselectedLabelColor: AppColors.brownSoft,
              indicatorColor: AppColors.terracotta,
              dividerColor: AppColors.border,
              labelStyle: AppText.body(14, weight: FontWeight.w800),
              tabs: const [
                Tab(text: 'Meus animais'),
                Tab(text: 'Interesses recebidos'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _MyPetsTab(user: user),
                  _ReceivedInterestsTab(user: user),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyPetsTab extends StatelessWidget {
  const _MyPetsTab({required this.user});
  final AppUser user;

  Future<void> _confirmDelete(BuildContext context, Pet pet) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Excluir ${pet.name}?', style: AppText.display(22)),
        content: Text(
          'O animal deixará de aparecer para os adotantes. Essa ação não pode ser desfeita.',
          style: AppText.body(14, color: AppColors.brownSoft, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<PetsBloc>().add(PetDeleted(pet.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PetsBloc, PetsState>(
      builder: (context, state) {
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        final mine = state.pets.where((p) => p.ownerId == user.uid).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            ElevatedButton.icon(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.registerPet),
              icon: const Icon(Icons.add),
              label: const Text('Cadastrar novo animal'),
            ),
            const SizedBox(height: 16),
            if (mine.isEmpty)
              _emptyBox(
                'Você ainda não cadastrou animais',
                'Cadastre o primeiro para que adotantes possam encontrá-lo.',
              ),
            for (final pet in mine) _myPetTile(context, pet),
          ],
        );
      },
    );
  }

  Widget _myPetTile(BuildContext context, Pet pet) {
    final available = pet.status == PetStatus.available;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          PetImage(
            source: pet.photo,
            emoji: pet.type.emoji,
            width: 72,
            height: 72,
            borderRadius: BorderRadius.circular(16),
            iconSize: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pet.name, style: AppText.display(18)),
                Text(
                  '${pet.type.label} · ${pet.age}',
                  style: AppText.body(12.5, color: AppColors.brownSoft),
                ),
                const SizedBox(height: 6),
                StatusBadge(status: pet.status),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'edit') {
                Navigator.of(context)
                    .pushNamed(AppRoutes.registerPet, arguments: pet);
              } else if (v == 'status') {
                context.read<PetsBloc>().add(
                  PetStatusChanged(
                    pet.id,
                    available ? PetStatus.inProcess : PetStatus.available,
                  ),
                );
              } else if (v == 'delete') {
                _confirmDelete(context, pet);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Editar')),
              PopupMenuItem(
                value: 'status',
                child: Text(
                  available
                      ? 'Marcar como em adoção'
                      : 'Marcar como disponível',
                ),
              ),
              const PopupMenuItem(value: 'delete', child: Text('Excluir')),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceivedInterestsTab extends StatelessWidget {
  const _ReceivedInterestsTab({required this.user});
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InterestBloc, InterestState>(
      builder: (context, state) {
        if (state.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.interests.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _emptyBox(
                'Nenhum interesse recebido',
                'Quando um adotante demonstrar interesse em um dos seus animais, ele aparece aqui.',
              ),
            ],
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [for (final i in state.interests) _receivedTile(i)],
        );
      },
    );
  }

  Widget _receivedTile(Interest i) {
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.brownSoft),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: AppText.body(13, color: AppColors.brownSoft),
            ),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(i.adopterName, style: AppText.display(18))),
              Text(
                formatDate(i.createdAt),
                style: AppText.body(12, color: AppColors.brownSoft),
              ),
            ],
          ),
          Text.rich(
            TextSpan(
              style: AppText.body(14, color: AppColors.brownSoft),
              children: [
                const TextSpan(text: 'quer adotar '),
                TextSpan(
                  text: i.petName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.terracotta,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          line(
            Icons.phone_outlined,
            '${i.phone}${i.contactByWhatsapp ? ' (WhatsApp)' : ''}',
          ),
          line(Icons.location_on_outlined, i.address),
          line(
            Icons.home_outlined,
            '${i.housing} · ${i.hadPets ? 'já teve animais' : 'primeiro animal'} · ${i.hoursAtHome} h/dia em casa',
          ),
          if (i.reason.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.sand,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(i.reason, style: AppText.body(13, height: 1.4)),
            ),
          ],
        ],
      ),
    );
  }
}

// ======================= ADOTANTE =======================

class _AdopterBody extends StatelessWidget {
  const _AdopterBody({required this.user});
  final AppUser user;

  Pet? _findPet(List<Pet> pets, String id) {
    for (final p in pets) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _confirmCancel(BuildContext context, Interest i) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Cancelar interesse?', style: AppText.display(22)),
        content: Text(
          'Seu interesse por ${i.petName} será removido e o abrigo deixará de ver seus dados.',
          style: AppText.body(14, color: AppColors.brownSoft, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Manter'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('Cancelar interesse'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<InterestBloc>().add(InterestCancelled(i.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<InterestBloc, InterestState>(
      listenWhen: (prev, curr) => prev.op != curr.op,
      listener: (context, state) {
        if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
        if (state.op == InterestOp.deleted) {
          showAppSnack(context, 'Interesse cancelado');
        } else if (state.op == InterestOp.failed) {
          showAppSnack(context, state.error ?? 'Algo deu errado.');
        }
      },
      child: Column(
        children: [
          _AccountHeader(user: user),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Meus interesses', style: AppText.display(24)),
            ),
          ),
          Expanded(child: _list(context)),
        ],
      ),
    );
  }

  Widget _list(BuildContext context) {
    final interestState = context.watch<InterestBloc>().state;
    final pets = context.watch<PetsBloc>().state.pets;

    if (interestState.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (interestState.interests.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _emptyBox(
            'Você ainda não demonstrou interesse',
            'Escolha um animal e envie seu interesse para o abrigo.',
            action: ElevatedButton(
              onPressed: () => Navigator.of(context)
                  .pushNamed(AppRoutes.pets, arguments: PetStatus.available),
              child: const Text('Ver animais disponíveis'),
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        for (final i in interestState.interests)
          _interestTile(context, i, _findPet(pets, i.petId)),
      ],
    );
  }

  Widget _interestTile(BuildContext context, Interest i, Pet? pet) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              PetImage(
                source: pet?.photo,
                emoji: pet?.type.emoji,
                width: 72,
                height: 72,
                borderRadius: BorderRadius.circular(16),
                iconSize: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i.petName, style: AppText.display(18)),
                    Text(
                      i.shelter,
                      style: AppText.body(12.5, color: AppColors.brownSoft),
                    ),
                    Text(
                      'Enviado em ${formatDate(i.createdAt)}',
                      style: AppText.body(12, color: AppColors.brownSoft),
                    ),
                    const SizedBox(height: 6),
                    if (pet != null)
                      StatusBadge(status: pet.status)
                    else
                      const SizeTag('animal removido'),
                  ],
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _confirmCancel(context, i),
              icon: const Icon(Icons.close, size: 16),
              label: const Text('Cancelar interesse'),
            ),
          ),
        ],
      ),
    );
  }
}
