import 'package:flutter/material.dart';

import 'package:kedai_dull/core/data/models/order_item_model.dart';

class OrderProvider
    extends ChangeNotifier {

  List<OrderItemModel> cart = [];

  void addItem(
      OrderItemModel item){

    int index = cart.indexWhere(
      (e) => e.menuId ==
      item.menuId,
    );

    if(index != -1){

      cart[index] =
      OrderItemModel(
        menuId: item.menuId,
        menuName: item.menuName,
        qty: cart[index].qty + 1,
        price: item.price,
      );

    } else {

      cart.add(item);

    }

    notifyListeners();
  }

  void removeItem(int index){

    cart.removeAt(index);

    notifyListeners();
  }

  int get total {

    int sum = 0;

    for(var item in cart){

      sum += item.subtotal;

    }

    return sum;
  }

  void clear(){

    cart.clear();

    notifyListeners();
  }
}