enum PetType { dog, cat, rabbit, bird, other }

enum PetSize { small, medium, large }

enum PetStatus { available, inProcess }

extension PetTypeX on PetType {
  String get label => switch (this) {
    PetType.dog => 'Cachorro',
    PetType.cat => 'Gato',
    PetType.rabbit => 'Coelho',
    PetType.bird => 'Pássaro',
    PetType.other => 'Outro',
  };

  /// Usado como imagem de categoria quando o animal não tem foto.
  String get emoji => switch (this) {
    PetType.dog => '🐶',
    PetType.cat => '🐱',
    PetType.rabbit => '🐰',
    PetType.bird => '🐦',
    PetType.other => '🐾',
  };
}

extension PetSizeX on PetSize {
  String get label => switch (this) {
    PetSize.small => 'Pequeno',
    PetSize.medium => 'Médio',
    PetSize.large => 'Grande',
  };
}

extension PetStatusX on PetStatus {
  String get label => switch (this) {
    PetStatus.available => 'disponível',
    PetStatus.inProcess => 'em adoção',
  };
}

class Pet {
  const Pet({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.type,
    this.breed = 'SRD',
    required this.ageValue,
    this.ageInYears = true,
    this.weight,
    required this.size,
    this.status = PetStatus.available,
    this.description = '',
    required this.shelter,
    this.photo,
    this.vaccinated = false,
    this.neutered = false,
    this.energy = 3,
    this.highlight = false,
    this.createdAt,
  });

  final String id; // vazio = ainda não salvo
  final String ownerId; // uid do abrigo dono do animal
  final String name;
  final PetType type;
  final String breed;
  final int ageValue;
  final bool ageInYears; // false = meses
  final double? weight;
  final PetSize size;
  final PetStatus status;
  final String description;
  final String shelter;

  /// Foto em base64 (salva direto no Firestore). Pode ser null.
  final String? photo;
  final bool vaccinated;
  final bool neutered;
  final int energy; // 1..5
  final bool highlight;
  final DateTime? createdAt;

  /// Texto da idade, ex.: "6 meses", "1 ano".
  String get age {
    final unit = ageInYears
        ? (ageValue == 1 ? 'ano' : 'anos')
        : (ageValue == 1 ? 'mês' : 'meses');
    return '$ageValue $unit';
  }
}
