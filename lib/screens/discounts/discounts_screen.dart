import 'package:flutter/material.dart';

class DiscountsScreen extends StatelessWidget {
  const DiscountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Discounts & Coupons"),
        backgroundColor: Colors.green.shade600,
      ),
      body: const Center(
        child: Text(
          "🏷️ No Discounts & Coupons Avaible",
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      ),
    );
  }
}
