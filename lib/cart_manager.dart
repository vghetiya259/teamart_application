import 'package:flutter/material.dart';

class CartItem {
  final String title;
  final String subtitle;
  final double price;
  final String imgUrl;
  int quantity;

  CartItem({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.imgUrl,
    this.quantity = 1,
  });
}

class CartManager {
  // Cart ni badhi items ahiya store thashe
  static final ValueNotifier<List<CartItem>>
  cartItems = ValueNotifier<List<CartItem>>([
    // Testing mate 1 default item rakhi che (tame chaho to aa list khali [] rakhi shako)
    CartItem(
      title: 'Cappuccino',
      subtitle: 'Regular | White Sugar',
      price: 120,
      imgUrl:
          'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=200',
      quantity: 1,
    ),
  ]);

  // Product ne cart ma add karva mate aa function call karvu
  static void addToCart(CartItem newItem) {
    final currentList = List<CartItem>.from(cartItems.value);
    final index = currentList.indexWhere(
      (item) =>
          item.title == newItem.title && item.subtitle == newItem.subtitle,
    );

    if (index != -1) {
      currentList[index].quantity += 1;
    } else {
      currentList.add(newItem);
    }
    cartItems.value = currentList;
  }

  static void incrementQuantity(int index) {
    final currentList = List<CartItem>.from(cartItems.value);
    currentList[index].quantity += 1;
    cartItems.value = currentList;
  }

  static void decrementQuantity(int index) {
    final currentList = List<CartItem>.from(cartItems.value);
    if (currentList[index].quantity > 1) {
      currentList[index].quantity -= 1;
    } else {
      currentList.removeAt(index);
    }
    cartItems.value = currentList;
  }

  static double getTotalPrice() {
    double total = 0;
    for (var item in cartItems.value) {
      total += item.price * item.quantity;
    }
    return total;
  }
}
