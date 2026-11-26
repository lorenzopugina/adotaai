import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/app_exception.dart';
import '../data/pet_provider.dart';
import '../models/pet.dart';

// ---------------- EVENTOS ----------------
sealed class PetsEvent {
  const PetsEvent();
}

/// Começa a "ouvir" a coleção de animais (tempo real).
class PetsStarted extends PetsEvent {
  const PetsStarted();
}

/// Salva um animal: id vazio = cadastrar | id preenchido = editar.
class PetSaved extends PetsEvent {
  const PetSaved(this.pet);
  final Pet pet;
}

class PetDeleted extends PetsEvent {
  const PetDeleted(this.id);
  final String id;
}

class PetStatusChanged extends PetsEvent {
  const PetStatusChanged(this.id, this.status);
  final String id;
  final PetStatus status;
}

// ---------------- ESTADO ----------------
/// Resultado da última operação de escrita (usado pela tela para
/// mostrar SnackBar / navegar).
enum PetsOp { idle, saving, saved, updated, deleted, failed }

class PetsState {
  const PetsState({
    this.pets = const [],
    this.loading = true,
    this.op = PetsOp.idle,
    this.error,
  });

  final List<Pet> pets;
  final bool loading;
  final PetsOp op;
  final String? error;

  PetsState copyWith({
    List<Pet>? pets,
    bool? loading,
    PetsOp? op,
    String? error,
  }) => PetsState(
    pets: pets ?? this.pets,
    loading: loading ?? this.loading,
    op: op ?? this.op,
    error: error, // sempre substitui (omitido = sem erro)
  );
}

// ---------------- BLOC ----------------
class PetsBloc extends Bloc<PetsEvent, PetsState> {
  PetsBloc(this._provider) : super(const PetsState()) {
    on<PetsStarted>(_onStarted);
    on<PetSaved>(_onSaved);
    on<PetDeleted>(_onDeleted);
    on<PetStatusChanged>(_onStatusChanged);
  }

  final PetProvider _provider;

  Future<void> _onStarted(PetsStarted e, Emitter<PetsState> emit) {
    // A cada mudança no Firestore, emite a lista nova.
    return emit.forEach<List<Pet>>(
      _provider.watchAll(),
      onData: (pets) => state.copyWith(pets: pets, loading: false),
      onError: (err, _) => state.copyWith(
        loading: false,
        error: errorMessage(
          err,
          fallback: 'Não foi possível carregar os animais.',
        ),
      ),
    );
  }

  Future<void> _onSaved(PetSaved e, Emitter<PetsState> emit) async {
    emit(state.copyWith(op: PetsOp.saving));
    try {
      if (e.pet.id.isEmpty) {
        await _provider.add(e.pet);
      } else {
        await _provider.update(e.pet);
      }
      emit(state.copyWith(op: PetsOp.saved));
    } catch (err) {
      emit(
        state.copyWith(
          op: PetsOp.failed,
          error: errorMessage(
            err,
            fallback: 'Não foi possível salvar o animal.',
          ),
        ),
      );
    }
  }

  Future<void> _onDeleted(PetDeleted e, Emitter<PetsState> emit) async {
    emit(state.copyWith(op: PetsOp.saving));
    try {
      await _provider.delete(e.id);
      emit(state.copyWith(op: PetsOp.deleted));
    } catch (err) {
      emit(
        state.copyWith(
          op: PetsOp.failed,
          error: errorMessage(err, fallback: 'Não foi possível excluir.'),
        ),
      );
    }
  }

  Future<void> _onStatusChanged(
    PetStatusChanged e,
    Emitter<PetsState> emit,
  ) async {
    emit(state.copyWith(op: PetsOp.saving));
    try {
      await _provider.setStatus(e.id, e.status);
      emit(state.copyWith(op: PetsOp.updated));
    } catch (err) {
      emit(
        state.copyWith(
          op: PetsOp.failed,
          error: errorMessage(err, fallback: 'Não foi possível atualizar.'),
        ),
      );
    }
  }
}
