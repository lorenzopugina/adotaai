import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/app_exception.dart';
import '../data/interest_provider.dart';
import '../models/app_user.dart';
import '../models/interest.dart';

// ---------------- EVENTOS ----------------
sealed class InterestEvent {
  const InterestEvent();
}

/// Disparado quando o usuário loga/desloga (user = null para parar).
/// Abrigo vê interesses RECEBIDOS; adotante vê os que ENVIOU.
class InterestWatchRequested extends InterestEvent {
  const InterestWatchRequested(this.user);
  final AppUser? user;
}

class InterestSent extends InterestEvent {
  const InterestSent(this.interest);
  final Interest interest;
}

class InterestCancelled extends InterestEvent {
  const InterestCancelled(this.id);
  final String id;
}

class _InterestsUpdated extends InterestEvent {
  const _InterestsUpdated(this.interests);
  final List<Interest> interests;
}

class _InterestsFailed extends InterestEvent {
  const _InterestsFailed(this.message);
  final String message;
}

// ---------------- ESTADO ----------------
enum InterestOp { idle, saving, saved, deleted, failed }

class InterestState {
  const InterestState({
    this.interests = const [],
    this.loading = false,
    this.op = InterestOp.idle,
    this.error,
  });

  final List<Interest> interests;
  final bool loading;
  final InterestOp op;
  final String? error;

  InterestState copyWith({
    List<Interest>? interests,
    bool? loading,
    InterestOp? op,
    String? error,
  }) => InterestState(
    interests: interests ?? this.interests,
    loading: loading ?? this.loading,
    op: op ?? this.op,
    error: error,
  );
}

// ---------------- BLOC ----------------
class InterestBloc extends Bloc<InterestEvent, InterestState> {
  InterestBloc(this._provider) : super(const InterestState()) {
    on<InterestWatchRequested>(_onWatch);
    on<_InterestsUpdated>(
      (e, emit) => emit(state.copyWith(interests: e.interests, loading: false)),
    );
    on<_InterestsFailed>(
      (e, emit) => emit(state.copyWith(loading: false, error: e.message)),
    );
    on<InterestSent>(_onSent);
    on<InterestCancelled>(_onCancelled);
  }

  final InterestProvider _provider;
  StreamSubscription<List<Interest>>? _sub;

  void _onWatch(InterestWatchRequested e, Emitter<InterestState> emit) {
    _sub?.cancel();
    final user = e.user;
    if (user == null) {
      emit(const InterestState());
      return;
    }
    emit(const InterestState(loading: true));
    final stream = user.isShelter
        ? _provider.watchByOwner(user.uid)
        : _provider.watchByAdopter(user.uid);
    _sub = stream.listen(
      (list) => add(_InterestsUpdated(list)),
      onError: (err) => add(
        _InterestsFailed(
          errorMessage(
            err,
            fallback: 'Não foi possível carregar os interesses.',
          ),
        ),
      ),
    );
  }

  Future<void> _onSent(InterestSent e, Emitter<InterestState> emit) async {
    final already = state.interests.any((i) => i.petId == e.interest.petId);
    if (already) {
      emit(
        state.copyWith(
          op: InterestOp.failed,
          error: 'Você já demonstrou interesse por este animal.',
        ),
      );
      return;
    }
    emit(state.copyWith(op: InterestOp.saving));
    try {
      await _provider.add(e.interest);
      emit(state.copyWith(op: InterestOp.saved));
    } catch (err) {
      emit(
        state.copyWith(
          op: InterestOp.failed,
          error: errorMessage(
            err,
            fallback: 'Não foi possível enviar seu interesse.',
          ),
        ),
      );
    }
  }

  Future<void> _onCancelled(
    InterestCancelled e,
    Emitter<InterestState> emit,
  ) async {
    emit(state.copyWith(op: InterestOp.saving));
    try {
      await _provider.delete(e.id);
      emit(state.copyWith(op: InterestOp.deleted));
    } catch (err) {
      emit(
        state.copyWith(
          op: InterestOp.failed,
          error: errorMessage(err, fallback: 'Não foi possível cancelar.'),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
