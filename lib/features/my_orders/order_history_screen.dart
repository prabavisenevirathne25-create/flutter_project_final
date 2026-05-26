import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_project_final/controllers/order_confirmation_controller.dart';
import 'package:flutter_project_final/controllers/auth_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderHistoryScreen extends StatelessWidget {
  OrderHistoryScreen({super.key});

  final ConfirmController controller = Get.put(ConfirmController());
  final AuthController authController = Get.find<AuthController>();

  @override
  Widget build(BuildContext context) {
    final userId = authController.user?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("My Orders")),
      body: userId == null
          ? const Center(child: Text("Please login first"))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: controller.getUserOrdersStream(), // ✅ FIXED
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return const Center(child: Text("Error loading orders"));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No orders found"));
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = docs[i].data();

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: const Icon(Icons.shopping_bag),
                        title: Text("Order ID: ${data['orderId'] ?? ''}"),
                        subtitle: Text("Status: ${data['status'] ?? ''}"),
                        trailing: Text("Rs. ${data['totalAmount'] ?? 0}"),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}