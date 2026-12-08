class Character {
  const Character({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.species,
    required this.origin,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    final origin = json['origin'] as Map<String, dynamic>;

    return Character(
      id: json['id'] as int,
      name: json['name'] as String,
      imageUrl: json['image'] as String,
      species: json['species'] as String,
      origin: origin['name'] as String,
    );
  }

  final int id;
  final String name;
  final String imageUrl;
  final String species;
  final String origin;
}
