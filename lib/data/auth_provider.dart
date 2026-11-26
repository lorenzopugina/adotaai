import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import 'app_exception.dart';

/// DATA PROVIDER de autenticação.
/// - Firebase Authentication: e-mail/senha
/// - Firestore (coleção `users`): perfil (adotante ou abrigo)
class AuthProvider {
  AuthProvider({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  /// Usuário que já estava logado (o Firebase guarda a sessão).
  Future<AppUser?> currentUser() async {
    final fbUser = await _auth.authStateChanges().first;
    if (fbUser == null) return null;
    return _fetchProfile(fbUser.uid);
  }

  Future<AppUser> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = await _fetchProfile(cred.user!.uid);
      if (user == null) {
        await _auth.signOut();
        throw const AppException(
          'Perfil não encontrado. Crie sua conta novamente.',
        );
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AppException(_authMessage(e.code));
    }
  }

  Future<AppUser> signUp(AppUser draft, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: draft.email.trim(),
        password: password,
      );
      final user = draft.copyWith(uid: cred.user!.uid);
      try {
        await _users.doc(user.uid).set(_toMap(user));
      } catch (_) {
        // Não deixa uma conta "sem perfil" no Authentication.
        await cred.user!.delete();
        rethrow;
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AppException(_authMessage(e.code));
    }
  }

  Future<void> signOut() => _auth.signOut();

  // ---------- helpers ----------

  Future<AppUser?> _fetchProfile(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return _fromMap(uid, doc.data()!);
  }

  Map<String, dynamic> _toMap(AppUser u) => {
    'name': u.name,
    'email': u.email,
    'role': u.role.name,
    'phone': u.phone,
    'orgName': u.orgName,
    'cnpj': u.cnpj,
    'orgType': u.orgType,
    'animalsCount': u.animalsCount,
  };

  AppUser _fromMap(String uid, Map<String, dynamic> m) => AppUser(
    uid: uid,
    name: m['name'] as String? ?? '',
    email: m['email'] as String? ?? '',
    role: m['role'] == 'shelter' ? AuthRole.shelter : AuthRole.adopter,
    phone: m['phone'] as String?,
    orgName: m['orgName'] as String?,
    cnpj: m['cnpj'] as String?,
    orgType: m['orgType'] as String?,
    animalsCount: (m['animalsCount'] as num?)?.toInt(),
  );

  String _authMessage(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'Senha fraca. Use pelo menos 8 caracteres.';
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde um pouco e tente de novo.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Não foi possível autenticar ($code).';
    }
  }
}
