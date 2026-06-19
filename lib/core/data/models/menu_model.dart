class MenuModel {
  int? id;
  String name;
  int price;
  String category;
  int isActive;

  MenuModel({
    this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.isActive,
  });

  factory MenuModel.fromMap(
      Map<String,dynamic> json){
    return MenuModel(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      category: json['category'],
      isActive: json['is_active'],
    );
  }
}