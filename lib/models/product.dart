class Product {
  static const int mysteryId = 10001;
  bool get isMystery => id == mysteryId;
  final DateTime? roastDate;
  final bool roastDateIsDemo;
  final int id;
  final String name;
  final String country;
  final String region;
  final String roast;
  final int roastLevel;
  final int price;
  final int weight;
  final List<String> tastingNotes;
  final String description;
  final List<String> brewingMethods;
  final String imageFront;
  final String imageBack;
  final String stampImage;
  final int stock;
  final double rating;
  final bool isFeatured;

  const Product({
    required this.id,
    this.roastDate,
    this.roastDateIsDemo = false,
    required this.name,
    required this.country,
    required this.region,
    required this.roast,
    required this.roastLevel,
    required this.price,
    required this.weight,
    required this.tastingNotes,
    required this.description,
    required this.brewingMethods,
    required this.imageFront,
    required this.imageBack,
    required this.stampImage,
    required this.stock,
    required this.rating,
    required this.isFeatured,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      roastDate: DateTime.tryParse(json['roast_date']?.toString() ?? ''),
      roastDateIsDemo: json['roast_date_is_demo'] == true,
      name: json['name'] as String,
      country: json['country'] as String,
      region: json['region'] as String,
      roast: json['roast'] as String,
      roastLevel: (json['roast_level'] as num).toInt(),
      price: (json['price'] as num).toInt(),
      weight: (json['weight'] as num).toInt(),
      tastingNotes: List<String>.from(json['tasting_notes'] ?? []),
      description: json['description'] as String,
      brewingMethods: List<String>.from(json['brewing_methods'] ?? []),
      imageFront: json['image_front'] as String,
      imageBack: json['image_back'] as String,
      stampImage: json['stamp_image'] as String,
      stock: (json['stock'] as num).toInt(),
      rating: (json['rating'] as num).toDouble(),
      isFeatured: json['is_featured'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roast_date': roastDate?.toIso8601String().split('T').first,
      'roast_date_is_demo': roastDateIsDemo,
      'name': name,
      'country': country,
      'region': region,
      'roast': roast,
      'roast_level': roastLevel,
      'price': price,
      'weight': weight,
      'tasting_notes': tastingNotes,
      'description': description,
      'brewing_methods': brewingMethods,
      'image_front': imageFront,
      'image_back': imageBack,
      'stamp_image': stampImage,
      'stock': stock,
      'rating': rating,
      'is_featured': isFeatured,
    };
  }

  bool get isAvailable => stock > 0;

  String get formattedPrice {
    return '${price.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ' ')} ₸';
  }

  String get roastIcon {
    switch (roast.toLowerCase()) {
      case 'light':
        return 'assets/images/branding/roast_light.png';
      case 'dark':
        return 'assets/images/branding/roast_dark.png';
      default:
        return 'assets/images/branding/roast_medium.png';
    }
  }
}
