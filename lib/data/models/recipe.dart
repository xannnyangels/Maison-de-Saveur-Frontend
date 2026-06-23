class Recipe {
  final String id;
  final String userId;
  final String username; // Nama uploader
  final String title;
  final String? description;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> steps;
  final DateTime createdAt;

  Recipe({
    required this.id,
    required this.userId,
    required this.username,
    required this.title,
    this.description,
    required this.imageUrl,
    required this.ingredients,
    required this.steps,
    required this.createdAt,
  });

  Recipe copyWith({
    String? id,
    String? userId,
    String? username,
    String? title,
    String? description,
    String? imageUrl,
    List<String>? ingredients,
    List<String>? steps,
    DateTime? createdAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
