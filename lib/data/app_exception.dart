import 'package:firebase_core/firebase_core.dart';

/// Erro "amigável" para mostrar ao usuário.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Converte qualquer erro em uma mensagem em português.
String errorMessage(
  Object error, {
  String fallback = 'Algo deu errado. Tente novamente.',
}) {
  if (error is AppException) return error.message;
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return 'Sem permissão para esta ação (confira as regras do Firestore).';
      case 'unavailable':
      case 'network-request-failed':
        return 'Sem conexão com o servidor. Verifique sua internet.';
    }
  }
  return fallback;
}
