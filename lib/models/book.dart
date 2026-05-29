
class Book {
  final int? id;
  final String name;
  final String writer;
  final String category;
  final double costPrice;
  final double? sellingPrice;
  final int stock;
  final DateTime dateAdded;
  final String? description;
  final int coverColorIndex; // Store an index for dynamic visual gradients
  final String? coverImagePath; // Path to custom uploaded book cover image

  Book({
    this.id,
    required this.name,
    required this.writer,
    required this.category,
    required this.costPrice,
    this.sellingPrice,
    required this.stock,
    required this.dateAdded,
    this.description,
    this.coverColorIndex = 0,
    this.coverImagePath,
  });

  // Convert a Book to a Map for SQLite insertion/updates
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'writer': writer,
      'category': category,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
      'stock': stock,
      'date_added': dateAdded.toIso8601String(),
      'description': description,
      'cover_color_index': coverColorIndex,
      'cover_image_path': coverImagePath,
    };
  }

  // Create a Book from a Map loaded from SQLite
  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      writer: map['writer'] as String? ?? '',
      category: map['category'] as String? ?? 'Uncategorized',
      costPrice: (map['cost_price'] as num?)?.toDouble() ?? 0.0,
      sellingPrice: (map['selling_price'] as num?)?.toDouble(),
      stock: map['stock'] as int? ?? 0,
      dateAdded: map['date_added'] != null 
          ? DateTime.tryParse(map['date_added'] as String) ?? DateTime.now()
          : DateTime.now(),
      description: map['description'] as String?,
      coverColorIndex: map['cover_color_index'] as int? ?? 0,
      coverImagePath: map['cover_image_path'] as String?,
    );
  }

  // Copy helper method for updating specific fields
  Book copyWith({
    int? id,
    String? name,
    String? writer,
    String? category,
    double? costPrice,
    double? sellingPrice,
    int? stock,
    DateTime? dateAdded,
    String? description,
    int? coverColorIndex,
    String? coverImagePath,
  }) {
    return Book(
      id: id ?? this.id,
      name: name ?? this.name,
      writer: writer ?? this.writer,
      category: category ?? this.category,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      stock: stock ?? this.stock,
      dateAdded: dateAdded ?? this.dateAdded,
      description: description ?? this.description,
      coverColorIndex: coverColorIndex ?? this.coverColorIndex,
      coverImagePath: coverImagePath ?? this.coverImagePath,
    );
  }
}
