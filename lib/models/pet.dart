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
    required this.name,
    required this.type,
    required this.breed,
    required this.age,
    required this.size,
    required this.status,
    required this.description,
    required this.shelter,
    this.imageUrl,
  });

  final String id;
  final String name;
  final PetType type;
  final String breed;
  final String age;
  final PetSize size;
  final PetStatus status;
  final String description;
  final String shelter;

  /// 👉 PONTO ÚNICO PARA LINKAR IMAGENS
  /// - null          -> mostra o placeholder
  /// - 'https://...' -> carrega da internet (Image.network)
  /// - 'assets/...'  -> carrega do projeto (Image.asset)
  final String? imageUrl;
}

/// Dados de exemplo (somente para o front-end).
/// Quando tiver as imagens, preencha o campo `imageUrl` de cada pet.
const List<Pet> mockPets = [
  Pet(
    id: '1',
    name: 'Pipoca',
    type: PetType.dog,
    breed: 'Pinscher',
    age: '6 meses',
    size: PetSize.small,
    status: PetStatus.available,
    shelter: 'ONG Patinhas',
    description:
        'Pipoca é pura energia! Adora brincar de bolinha e aprende comandos rápido.',
         imageUrl: 'assets/images/pipoca.jpg',
  ),
  Pet(
    id: '2',
    name: 'Luna',
    type: PetType.cat,
    breed: 'SRD',
    age: '2 anos',
    size: PetSize.medium,
    status: PetStatus.inProcess,
    shelter: 'ONG Patinhas',
    description:
        'Luna é tímida no começo, mas se torna a melhor amiga da casa em pouco tempo. Ama janelas ensolaradas.',
        imageUrl: 'assets/images/hero.jpg',
  ),
  Pet(
    id: '3',
    name: 'Thor',
    type: PetType.dog,
    breed: 'Pastor Australiano',
    age: '3 anos',
    size: PetSize.large,
    status: PetStatus.available,
    shelter: 'Abrigo Amigo Fiel',
    description:
        'Brincalhão e muito carinhoso. Precisa de espaço para correr e de passeios diários.',
        imageUrl: 'assets/images/pipoca.jpg',
  ),
  Pet(
    id: '4',
    name: 'Caramelo',
    type: PetType.dog,
    breed: 'SRD',
    age: '1 ano',
    size: PetSize.medium,
    status: PetStatus.available,
    shelter: 'ONG Patinhas',
    description:
        'Dócil, sociável e ótimo com crianças. Já é castrado e vacinado.',
        imageUrl: 'assets/images/luna.jpg',
  ),
  Pet(
    id: '5',
    name: 'Mel',
    type: PetType.dog,
    breed: 'Golden Retriever',
    age: '8 meses',
    size: PetSize.large,
    status: PetStatus.available,
    shelter: 'Lar das Patinhas',
    description:
        'Filhote cheia de amor para dar. Adora água e se dá bem com outros cães.',
        imageUrl: 'assets/images/luna.jpg',
  ),
  Pet(
    id: '6',
    name: 'Mimi',
    type: PetType.cat,
    breed: 'Siamês',
    age: '8 meses',
    size: PetSize.small,
    status: PetStatus.available,
    shelter: 'Lar das Patinhas',
    description:
        'Curiosa e conversadora. Gosta de colo e de brincar com bolinhas de papel.',
        imageUrl: 'assets/images/hero.jpg',
  ),
  Pet(
    id: '7',
    name: 'Bolinha',
    type: PetType.dog,
    breed: 'Shih-tzu',
    age: '4 anos',
    size: PetSize.small,
    status: PetStatus.inProcess,
    shelter: 'Abrigo Amigo Fiel',
    description:
        'Companheiro tranquilo, perfeito para apartamento. Adora um cafuné.',
        imageUrl: 'assets/images/pipoca.jpg',
  ),
  Pet(
    id: '8',
    name: 'Simba',
    type: PetType.cat,
    breed: 'SRD',
    age: '1 ano',
    size: PetSize.medium,
    status: PetStatus.available,
    shelter: 'ONG Patinhas',
    description:
        'Gato laranja, independente e muito carinhoso à noite. Se dá bem com outros gatos.',
        imageUrl: 'assets/images/hero.jpg',
  ),
];
