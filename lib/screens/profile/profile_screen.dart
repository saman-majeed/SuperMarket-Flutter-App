import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("User Profile"),
        backgroundColor: Colors.green,
      ),
      body: user == null
          ? const Center(child: Text("No user logged in"))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== User Info =====
                  ListTile(
                    leading:
                        const Icon(Icons.person, color: Colors.green, size: 40),
                    title: Text(user.displayName ?? "No Name"),
                    subtitle: Text(user.email ?? ""),
                  ),
                  const Divider(),

                  // ===== Order History =====
                  const Text("Order History",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .collection('orders')
                        .orderBy('timestamp', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(
                            child: CircularProgressIndicator());
                      }
                      if (snapshot.data!.docs.isEmpty) {
                        return const Text("No orders yet.");
                      }
                      return Column(
                        children: snapshot.data!.docs.map((doc) {
                          final order = doc.data() as Map<String, dynamic>;
                          final items = (order['items'] as List)
                              .map((e) => e['title'] + " x${e['quantity']}")
                              .toList();
                          final images = (order['items'] as List)
                              .map((e) => e['image'] as String)
                              .toList();
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Order #${doc.id}",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 5),
                                  SizedBox(
                                    height: 80,
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: items.length,
                                      itemBuilder: (context, index) {
                                        return Padding(
                                          padding:
                                              const EdgeInsets.only(right: 8.0),
                                          child: Column(
                                            children: [
                                              Image.network(
                                                images[index],
                                                width: 50,
                                                height: 50,
                                                fit: BoxFit.cover,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                items[index],
                                                style: const TextStyle(
                                                    fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                      "Total: Rs ${order['totalPrice'].toStringAsFixed(2)} • Status: ${order['status'] ?? 'Pending'}"),
                                  const SizedBox(height: 5),
                                  Text(
                                      "Payment: ${order['paymentMethod'] ?? 'N/A'}\nAddress: ${order['address'] ?? 'N/A'}"),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const Divider(),

                  // ===== Discounts & Vouchers =====
                  const Text("Your Vouchers & Discounts",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ListTile(
                    leading:
                        const Icon(Icons.local_offer, color: Colors.green),
                    title: const Text("View Discounts"),
                    onTap: () => Navigator.pushNamed(context, "/discounts"),
                  ),
                  const Divider(),

                  // ===== Logout Button =====
                  Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 12),
                      ),
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        Navigator.pushReplacementNamed(context, "/login");
                      },
                      child: const Text("Logout",
                          style: TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
