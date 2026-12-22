class Item {
  final String id;
  final String category;
  final double categoryConfidence;
  final String imageUrl;

  const Item({
    required this.id,
    required this.category,
    required this.categoryConfidence,
    required this.imageUrl,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'] as String,
      category: json['category'] as String,
      categoryConfidence: (json['category_confidence'] as num).toDouble(),
      imageUrl: json['image_url'] as String,
    );
  }
}

class Outfit {
  final String? id;
  final double score;
  final List<Item> items;
  final String? createdAt;

  const Outfit({
    this.id,
    required this.score,
    required this.items,
    this.createdAt,
  });

  List<String> get itemIds => items.map((item) => item.id).toList();

  factory Outfit.fromSuggestedJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>;
    return Outfit(
      score: (json['score'] as num).toDouble(),
      items: rawItems
          .map((item) => Item.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  factory Outfit.fromSavedJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>;
    return Outfit(
      id: json['id'] as String,
      score: (json['score'] as num).toDouble(),
      createdAt: json['created_at'] as String?,
      items: rawItems
          .map((item) => Item.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
