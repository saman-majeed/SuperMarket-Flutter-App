import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartItem {
  final String id;
  final String title;
  final String image;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.title,
    required this.image,
    required this.price,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "image": image,
      "price": price,
      "quantity": quantity,
    };
  }
}

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;

  int get itemCount => _items.length;

  int get totalQuantity =>
      _items.values.fold<int>(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.values.fold<double>(0, (sum, item) => sum + item.price * item.quantity);

  void addItem(String id, String title, String image, double price) {
    if (_items.containsKey(id)) {
      _items[id]!.quantity++;
    } else {
      _items[id] = CartItem(
        id: id,
        title: title,
        image: image,
        price: price,
      );
    }
    notifyListeners();
  }

  void removeItem(String id) {
    _items.remove(id);
    notifyListeners();
  }

  void increaseQuantity(String id) {
    if (_items.containsKey(id)) {
      _items[id]!.quantity++;
      notifyListeners();
    }
  }

  void decreaseQuantity(String id) {
    if (_items.containsKey(id) && _items[id]!.quantity > 1) {
      _items[id]!.quantity--;
    } else {
      _items.remove(id);
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  /// NEW: Place Order into Firestore
  Future<void> placeOrder({
    required String address,
    required String paymentMethod,
  }) async {
    if (_items.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception("User not logged in");
    }

    final orderData = {
      "items": _items.values.map((item) => item.toMap()).toList(),
      "totalPrice": totalPrice,
      "totalQuantity": totalQuantity,
      "address": address,
      "paymentMethod": paymentMethod,
      "timestamp": FieldValue.serverTimestamp(),
      "status": "Pending", // later you can update status to "Delivered"
    };

    final userOrdersRef = FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("orders");

    await userOrdersRef.add(orderData);

    clearCart(); // empty cart after placing order
  }
}
