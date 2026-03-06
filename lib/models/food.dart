class Food {

  final String id;
  final String name;
  final String category;
  final String area;
  final String image;

  Food({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.image,
  });

  factory Food.fromJson(Map<String, dynamic> json) {

    return Food(
      id: json['idMeal'],
      name: json['strMeal'],
      category: json['strCategory'],
      area: json['strArea'],
      image: json['strMealThumb'],
    );
  }
}