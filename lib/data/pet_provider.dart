import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/pet.dart';

/// DATA PROVIDER dos animais (coleção `pets` no Firestore).
class PetProvider {
  PetProvider({FirebaseFirestore? firestore})
    : _col = (firestore ?? FirebaseFirestore.instance).collection('pets');

  final CollectionReference<Map<String, dynamic>> _col;

  /// Lê os animais em TEMPO REAL (a lista se atualiza sozinha).
  Stream<List<Pet>> watchAll() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => _fromMap(d.id, d.data())).toList());

  /// CREATE
  Future<void> add(Pet pet) =>
      _col.add({..._toMap(pet), 'createdAt': FieldValue.serverTimestamp()});

  /// UPDATE (edição completa)
  Future<void> update(Pet pet) => _col.doc(pet.id).update(_toMap(pet));

  /// UPDATE (somente o status)
  Future<void> setStatus(String id, PetStatus status) =>
      _col.doc(id).update({'status': status.name});

  /// DELETE
  Future<void> delete(String id) => _col.doc(id).delete();

  // ---------- conversão Pet <-> Map ----------

  Map<String, dynamic> _toMap(Pet p) => {
    'ownerId': p.ownerId,
    'name': p.name,
    'type': p.type.name,
    'breed': p.breed,
    'ageValue': p.ageValue,
    'ageInYears': p.ageInYears,
    'weight': p.weight,
    'size': p.size.name,
    'status': p.status.name,
    'description': p.description,
    'shelter': p.shelter,
    'photo': p.photo,
    'vaccinated': p.vaccinated,
    'neutered': p.neutered,
    'energy': p.energy,
    'highlight': p.highlight,
  };

  Pet _fromMap(String id, Map<String, dynamic> m) => Pet(
    id: id,
    ownerId: m['ownerId'] as String? ?? '',
    name: m['name'] as String? ?? '',
    type: _byName(PetType.values, m['type'], PetType.other),
    breed: m['breed'] as String? ?? 'SRD',
    ageValue: (m['ageValue'] as num?)?.toInt() ?? 0,
    ageInYears: m['ageInYears'] as bool? ?? true,
    weight: (m['weight'] as num?)?.toDouble(),
    size: _byName(PetSize.values, m['size'], PetSize.medium),
    status: _byName(PetStatus.values, m['status'], PetStatus.available),
    description: m['description'] as String? ?? '',
    shelter: m['shelter'] as String? ?? '',
    photo: m['photo'] as String?,
    vaccinated: m['vaccinated'] as bool? ?? false,
    neutered: m['neutered'] as bool? ?? false,
    energy: (m['energy'] as num?)?.toInt() ?? 3,
    highlight: m['highlight'] as bool? ?? false,
    createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
  );

  T _byName<T extends Enum>(List<T> values, Object? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }
}
