import 'package:flutter/material.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Menu"),
        backgroundColor: Colors.green.shade600,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person, color: Colors.green),
            title: const Text("User Profile"),
            onTap: () => Navigator.pushNamed(context, "/profile"),
          ),
          ListTile(
            leading: const Icon(Icons.store, color: Colors.green),
            title: const Text("Product Catalog"),
            onTap: () => Navigator.pushNamed(context, "/catalog"),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_cart, color: Colors.green),
            title: const Text("Shopping Cart"),
            onTap: () => Navigator.pushNamed(context, "/cart"),
          ),
          ListTile(
            leading: const Icon(Icons.payment, color: Colors.green),
            title: const Text("Checkout System"),
            onTap: () => Navigator.pushNamed(context, "/checkout"),
          ),
          ListTile(
            leading: const Icon(Icons.local_offer, color: Colors.green),
            title: const Text("Discounts & Coupons"),
            onTap: () => Navigator.pushNamed(context, "/discounts"),
          ),
        ],
      ),
    );
  }
}
