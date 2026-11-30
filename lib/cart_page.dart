import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'payment_page.dart';

class CartPage extends StatelessWidget {
  final String userEmail;

  const CartPage({super.key, required this.userEmail});

  Widget _buildProductImage(String? imageString) {
    if (imageString == null || imageString.isEmpty) {
      return Container(
        width: 55,
        height: 55,
        color: Colors.grey[200],
        child: const Icon(Icons.local_cafe, color: Colors.brown),
      );
    }
    try {
      if (imageString.startsWith('http')) {
        return Image.network(
          imageString,
          width: 55,
          height: 55,
          fit: BoxFit.cover,
        );
      } else {
        String cleanBase64 = imageString.contains(',')
            ? imageString.split(',').last
            : imageString;
        return Image.memory(
          base64Decode(cleanBase64),
          width: 55,
          height: 55,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.broken_image, size: 40),
        );
      }
    } catch (e) {
      return const Icon(Icons.local_cafe, size: 40, color: Colors.brown);
    }
  }

  Future<void> _updateQuantity(
    String docId,
    int currentQty,
    int price,
    int change,
  ) async {
    int newQty = currentQty + change;
    final docRef = FirebaseFirestore.instance.collection('cart').doc(docId);

    if (newQty <= 0) {
      await docRef.delete();
    } else {
      await docRef.update({'quantity': newQty, 'total_price': newQty * price});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3DEC0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF3C2415)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Cart',
          style: TextStyle(
            color: Color(0xFF3C2415),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('cart')
            .where('user_email', isEqualTo: userEmail)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF4A2E2B)),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Your cart is empty!',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A2E2B),
                ),
              ),
            );
          }

          final cartDocs = snapshot.data!.docs;

          num grandTotal = 0;
          final List itemsList = [];

          for (var doc in cartDocs) {
            final data = doc.data() as Map<String, dynamic>;
            grandTotal += (data['total_price'] ?? 0);
            itemsList.add({
              'name': data['name'] ?? 'Product',
              'price': data['price'] ?? 0,
              'quantity': data['quantity'] ?? 1,
              'total_price': data['total_price'] ?? 0,
              'image': data['image'] ?? '',
            });
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartDocs.length,
                  itemBuilder: (context, index) {
                    final doc = cartDocs[index];
                    final data = doc.data() as Map<String, dynamic>;

                    final String name = data['name'] ?? 'Product';
                    final String description = data['description'] ?? '';
                    final int price = (data['price'] ?? 0).toInt();
                    final String priceLabel = data['price_label'] ?? '₹ $price';
                    final int quantity = (data['quantity'] ?? 1).toInt();
                    final int totalPrice =
                        (data['total_price'] ?? (price * quantity)).toInt();
                    final String imageStr = data['image'] ?? '';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: _buildProductImage(imageStr),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF3C2415),
                                  ),
                                ),
                                if (description.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    description,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 4),
                                Text(
                                  '$priceLabel  •  Total: ₹ $totalPrice',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF4A2E2B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              InkWell(
                                onTap: () => _updateQuantity(
                                  doc.id,
                                  quantity,
                                  price,
                                  -1,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE4CCAA),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.remove,
                                    size: 14,
                                    color: Color(0xFF4A2E2B),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                child: Text(
                                  '$quantity',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () =>
                                    _updateQuantity(doc.id, quantity, price, 1),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4A2E2B),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.add,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Grand Total',
                          style: TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        Text(
                          '₹ $grandTotal',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3C2415),
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PaymentPage(
                              userEmail: userEmail,
                              cartItems: itemsList,
                              grandTotal: grandTotal,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A2E2B),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Checkout',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
