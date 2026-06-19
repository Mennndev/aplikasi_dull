class OrderItemModel {

  int? id;
  int menuId;
  String menuName;
  int qty;
  int price;

  OrderItemModel({
    this.id,
    required this.menuId,
    required this.menuName,
    required this.qty,
    required this.price,
  });

  int get subtotal => qty * price;
}