import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/interest.dart';

/// DATA PROVIDER dos interesses de adoção (coleção `interests`).
class InterestProvider {
  InterestProvider({FirebaseFirestore? firestore})
    : _col = (firestore ?? FirebaseFirestore.instance).collection('interests');

  final CollectionReference<Map<String, dynamic>> _col;

  /// Interesses enviados por um adotante.
  Stream<List<Interest>> watchByAdopter(String adopterId) =>
      _watch(_col.where('adopterId', isEqualTo: adopterId));

  /// Interesses recebidos por um abrigo.
  Stream<List<Interest>> watchByOwner(String ownerId) =>
      _watch(_col.where('ownerId', isEqualTo: ownerId));

  /// CREATE – o id (animal + adotante) impede interesse duplicado.
  Future<void> add(Interest i) => _col.doc('${i.petId}_${i.adopterId}').set({
    'petId': i.petId,
    'petName': i.petName,
    'shelter': i.shelter,
    'ownerId': i.ownerId,
    'adopterId': i.adopterId,
    'adopterName': i.adopterName,
    'phone': i.phone,
    'address': i.address,
    'housing': i.housing,
    'hadPets': i.hadPets,
    'hoursAtHome': i.hoursAtHome,
    'condoAllowsPets': i.condoAllowsPets,
    'contactByWhatsapp': i.contactByWhatsapp,
    'reason': i.reason,
    'createdAt': FieldValue.serverTimestamp(),
  });

  /// DELETE
  Future<void> delete(String id) => _col.doc(id).delete();

  // ---------- helpers ----------

  Stream<List<Interest>> _watch(Query<Map<String, dynamic>> query) =>
      query.snapshots().map((snap) {
        final list = snap.docs.map((d) => _fromMap(d.id, d.data())).toList();
        // ordena aqui (evita criar índice composto no Firestore)
        list.sort(
          (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
            a.createdAt ?? DateTime.now(),
          ),
        );
        return list;
      });

  Interest _fromMap(String id, Map<String, dynamic> m) => Interest(
    id: id,
    petId: m['petId'] as String? ?? '',
    petName: m['petName'] as String? ?? '',
    shelter: m['shelter'] as String? ?? '',
    ownerId: m['ownerId'] as String? ?? '',
    adopterId: m['adopterId'] as String? ?? '',
    adopterName: m['adopterName'] as String? ?? '',
    phone: m['phone'] as String? ?? '',
    address: m['address'] as String? ?? '',
    housing: m['housing'] as String? ?? '',
    hadPets: m['hadPets'] as bool? ?? false,
    hoursAtHome: (m['hoursAtHome'] as num?)?.toInt() ?? 0,
    condoAllowsPets: m['condoAllowsPets'] as bool? ?? false,
    contactByWhatsapp: m['contactByWhatsapp'] as bool? ?? true,
    reason: m['reason'] as String? ?? '',
    createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
  );
}
