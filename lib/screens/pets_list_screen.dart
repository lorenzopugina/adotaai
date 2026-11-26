import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/pets_bloc.dart';
import '../models/pet.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/pet_card.dart';

class PetsListScreen extends StatefulWidget {
  const PetsListScreen({super.key});

  @override
  State<PetsListScreen> createState() => _PetsListScreenState();
}

class _PetsListScreenState extends State<PetsListScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  PetType? _type; // null = todos
  PetSize? _size; // null = todos
  PetStatus? _status; // null = todos
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    // "Quero adotar" abre a lista já filtrada por animais disponíveis.
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is PetStatus) _status = arg;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Pet> _filter(List<Pet> all) {
    final q = _query.trim().toLowerCase();
    return all.where((p) {
      if (_type != null && p.type != _type) return false;
      if (_size != null && p.size != _size) return false;
      if (_status != null && p.status != _status) return false;
      if (q.isNotEmpty &&
          !p.name.toLowerCase().contains(q) &&
          !p.breed.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AdotaAppBar(),
      drawer: const AppNavigationDrawer(),
      body: BlocBuilder<PetsBloc, PetsState>(
        builder: (context, state) {
          final pets = _filter(state.pets);
          // índice 0 = cabeçalho + filtros; depois, os cards (ou aviso)
          final itemCount = pets.isEmpty ? 2 : pets.length + 1;

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            itemCount: itemCount,
            itemBuilder: (context, index) {
              if (index == 0) return _header(pets.length, state.loading);
              if (pets.isEmpty) return _emptyState(state);
              return PetCard(pet: pets[index - 1]);
            },
          );
        },
      ),
    );
  }

  Widget _header(int count, bool loading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const BackLink(),
        const SizedBox(height: 8),
        Text('Todos os animais', style: AppText.display(36)),
        const SizedBox(height: 6),
        Text(
          loading
              ? 'Carregando...'
              : count == 1
              ? '1 animal encontrado'
              : '$count animais encontrados',
          style: AppText.body(15, color: AppColors.brownSoft),
        ),
        const SizedBox(height: 18),
        _filterCard(),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _filterCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.brown.withOpacity(0.07),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            style: AppText.body(14.5),
            decoration: InputDecoration(
              hintText: 'Buscar por nome ou raça...',
              prefixIcon: const Icon(Icons.search, color: AppColors.brownSoft),
              fillColor: AppColors.cream,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Tipo
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilterPill(
                label: 'Todos',
                selected: _type == null,
                onTap: () => setState(() => _type = null),
              ),
              FilterPill(
                label: 'Cachorro',
                selected: _type == PetType.dog,
                onTap: () => setState(() => _type = PetType.dog),
              ),
              FilterPill(
                label: 'Gato',
                selected: _type == PetType.cat,
                onTap: () => setState(() => _type = PetType.cat),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Porte
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilterPill(
                label: 'Todos',
                selected: _size == null,
                selectedColor: AppColors.brown,
                onTap: () => setState(() => _size = null),
              ),
              for (final s in PetSize.values)
                FilterPill(
                  label: s.label,
                  selected: _size == s,
                  selectedColor: AppColors.brown,
                  onTap: () => setState(() => _size = s),
                ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: AppColors.border),
          ),
          // Status
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilterPill(
                label: 'Todos os status',
                selected: _status == null,
                selectedColor: AppColors.brown,
                onTap: () => setState(() => _status = null),
              ),
              FilterPill(
                label: 'disponível',
                selected: _status == PetStatus.available,
                selectedColor: AppColors.brown,
                dotColor: AppColors.green,
                onTap: () => setState(() => _status = PetStatus.available),
              ),
              FilterPill(
                label: 'em adoção',
                selected: _status == PetStatus.inProcess,
                selectedColor: AppColors.brown,
                dotColor: AppColors.amber,
                onTap: () => setState(() => _status = PetStatus.inProcess),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyState(PetsState state) {
    if (state.loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final noData = state.pets.isEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.pets,
            size: 48,
            color: AppColors.terracotta.withOpacity(0.4),
          ),
          const SizedBox(height: 12),
          Text(
            state.error != null
                ? 'Não foi possível carregar'
                : noData
                ? 'Nenhum animal cadastrado ainda'
                : 'Nenhum animal encontrado',
            style: AppText.display(20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            state.error ??
                (noData
                    ? 'Quando um abrigo cadastrar animais, eles aparecem aqui.'
                    : 'Tente remover alguns filtros ou buscar por outro nome.'),
            textAlign: TextAlign.center,
            style: AppText.body(14, color: AppColors.brownSoft),
          ),
          if (!noData) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => setState(() {
                _searchCtrl.clear();
                _query = '';
                _type = null;
                _size = null;
                _status = null;
              }),
              child: const Text('Limpar filtros'),
            ),
          ],
        ],
      ),
    );
  }
}
