import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  // Product ID mujab quantity track karva mate
  final Map<String, int> _itemQuantities = {};

  Uint8List? _decodeBase64(String? base64Str) {
    if (base64Str == null || base64Str.isEmpty) return null;
    try {
      return base64Decode(base64Str);
    } catch (e) {
      return null;
    }
  }

  void _incrementQty(String docId, String title) {
    setState(() {
      _itemQuantities[docId] = (_itemQuantities[docId] ?? 0) + 1;
    });
  }

  void _decrementQty(String docId) {
    setState(() {
      final current = _itemQuantities[docId] ?? 0;
      if (current > 1) {
        _itemQuantities[docId] = current - 1;
      } else {
        _itemQuantities.remove(docId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const Text(
            'Shop',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'Serif',
              color: Color(0xFF3C2415),
            ),
          ),
          const Text(
            'Featured Products',
            style: TextStyle(fontSize: 11, color: Colors.brown),
          ),
          const SizedBox(height: 16),

          // Live Firebase 'product' Collection Stream
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('product')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF4A2E2B)),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Error loading products: ${snapshot.error}',
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                );
              }

              final docs = snapshot.data?.docs ?? [];

              if (docs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      'No products available right now.',
                      style: TextStyle(color: Colors.brown, fontSize: 13),
                    ),
                  ),
                );
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: docs.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.92,
                ),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final data = doc.data() as Map<String, dynamic>;

                  final String title =
                      data['name']?.toString() ?? 'Tea Product';
                  final String sub =
                      data['description']?.toString() ?? 'Finest Tea';
                  final String rawPrice = data['price']?.toString() ?? '0';
                  final String imageBase64 = data['image']?.toString() ?? '';

                  final String formattedPrice = rawPrice.startsWith('₹')
                      ? rawPrice
                      : '₹ $rawPrice';

                  final int qty = _itemQuantities[doc.id] ?? 0;

                  return _shopItem(
                    context,
                    docId: doc.id,
                    title: title,
                    sub: sub,
                    price: formattedPrice,
                    imageBase64: imageBase64,
                    quantity: qty,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _shopItem(
    BuildContext context, {
    required String docId,
    required String title,
    required String sub,
    required String price,
    required String imageBase64,
    required int quantity,
  }) {
    final Uint8List? imageBytes = _decodeBase64(imageBase64);

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageBytes != null
                    ? Image.memory(
                        imageBytes,
                        height: 95,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 95,
                        width: double.infinity,
                        color: const Color(0xFFF2D6AB),
                        child: const Icon(
                          Icons.local_cafe_rounded,
                          size: 36,
                          color: Color(0xFF4A2E18),
                        ),
                      ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white70,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_border,
                    size: 14,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3C2415),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9.5, color: Colors.grey),
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E5A1C),
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Quantity Stepper (- 1 +) or Single (+) Add Button
              if (quantity == 0)
                InkWell(
                  onTap: () => _incrementQty(docId, title),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A2E2B),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Icon(Icons.add, size: 14, color: Colors.white),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E2C3),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: const Color(0xFF4A2E2B),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () => _decrementQty(docId),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3),
                          child: Icon(
                            Icons.remove,
                            size: 13,
                            color: Color(0xFF4A2E2B),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          '$quantity',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2B1B12),
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _incrementQty(docId, title),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3),
                          child: Icon(
                            Icons.add,
                            size: 13,
                            color: Color(0xFF4A2E2B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
