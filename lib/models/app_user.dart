/// Perfil do usuário logado (salvo na coleção `users` do Firestore).
enum AuthRole { adopter, shelter }

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.orgName,
    this.cnpj,
    this.orgType,
    this.animalsCount,
  });

  final String uid;
  final String name; // adotante: nome completo | abrigo: nome do responsável
  final String email;
  final AuthRole role;
  final String? phone;
  final String? orgName;
  final String? cnpj;
  final String? orgType;
  final int? animalsCount;

  bool get isShelter => role == AuthRole.shelter;

  /// Nome mostrado na interface (abrigo usa o nome da organização).
  String get displayName =>
      (isShelter && (orgName ?? '').isNotEmpty) ? orgName! : name;

  AppUser copyWith({String? uid}) => AppUser(
    uid: uid ?? this.uid,
    name: name,
    email: email,
    role: role,
    phone: phone,
    orgName: orgName,
    cnpj: cnpj,
    orgType: orgType,
    animalsCount: animalsCount,
  );
}
