/// Interesse de um adotante por um animal (coleção `interests`).
class Interest {
  const Interest({
    this.id = '',
    required this.petId,
    required this.petName,
    required this.shelter,
    required this.ownerId,
    required this.adopterId,
    required this.adopterName,
    required this.phone,
    required this.address,
    required this.housing,
    required this.hadPets,
    required this.hoursAtHome,
    this.condoAllowsPets = false,
    this.contactByWhatsapp = true,
    required this.reason,
    this.createdAt,
  });

  final String id;
  final String petId;
  final String petName;
  final String shelter;
  final String ownerId; // uid do abrigo (dono do animal)
  final String adopterId; // uid do adotante
  final String adopterName;
  final String phone;
  final String address;
  final String housing; // 'Casa' | 'Apartamento'
  final bool hadPets;
  final int hoursAtHome;
  final bool condoAllowsPets;
  final bool contactByWhatsapp;
  final String reason;
  final DateTime? createdAt;
}
