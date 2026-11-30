import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ShopPage extends StatefulWidget {
  final String? userEmail;

  const ShopPage({super.key, this.userEmail});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  // Dareek product ni selected quantity track karva mate (default = 1)
  final Map<String, int> _itemQuantities = {};

  Uint8List? _decodeBase64(String? base64Str) {
    if (base64Str == null || base64Str.isEmpty) return null;
    try {
      return base64Decode(base64Str);
    } catch (e) {
      return null;
    }
  }

  int _getQty(String docId) => _itemQuantities[docId] ?? 1;

  void _incrementQty(String docId) {
    setState(() {
      _itemQuantities[docId] = _getQty(docId) + 1;
    });
  }

  void _decrementQty(String docId) {
    setState(() {
      final current = _getQty(docId);
      if (current > 1) {
        _itemQuantities[docId] = current - 1;
      }
    });
  }

  // Price string (jem ke "₹ 150 / 1kg" ke "150") mathi numeric price kadhva mate
  double _parseNumericPrice(String rawPrice) {
    final match = RegExp(r'(\d+(\.\d+)?)').firstMatch(rawPrice);
    if (match != null) {
      return double.tryParse(match.group(0)!) ?? 0.0;
    }
    return 0.0;
  }

  // Firebase 'cart' collection ma product store/update karva mate
  Future<void> _addToCart({
    required String productId,
    required String title,
    required String sub,
    required String rawPrice,
    required String imageBase64,
    required int quantity,
  }) async {
    try {
      final String userEmail =
          (widget.userEmail != null && widget.userEmail!.isNotEmpty)
          ? widget.userEmail!
          : 'guest@teamart.com';

      final double unitPrice = _parseNumericPrice(rawPrice);
      final CollectionReference cartRef = FirebaseFirestore.instance.collection(
        'cart',
      );

      // Check karo ke aa user na cart ma aa product pehla thi che ke nahi
      final QuerySnapshot existing = await cartRef
          .where('user_email', isEqualTo: userEmail)
          .where('product_id', isEqualTo: productId)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        // Jo product pehla thi cart ma hoy to quantity ane total_price update karo
        final doc = existing.docs.first;
        final data = doc.data() as Map<String, dynamic>;
        final int oldQty = (data['quantity'] is int)
            ? data['quantity']
            : int.tryParse(data['quantity']?.toString() ?? '0') ?? 0;
        final int newQty = oldQty + quantity;

        await cartRef.doc(doc.id).update({
          'quantity': newQty,
          'total_price': unitPrice * newQty,
          'added_at': FieldValue.serverTimestamp(),
        });
      } else {
        // Navo product 'cart' collection ma add karo
        await cartRef.add({
          'user_email': userEmail,
          'product_id': productId,
          'name': title,
          'description': sub,
          'price': unitPrice,
          'price_label': rawPrice,
          'quantity': quantity,
          'total_price': unitPrice * quantity,
          'image': imageBase64,
          'added_at': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$title (x$quantity) added to cart!'),
          duration: const Duration(seconds: 1),
          backgroundColor: const Color(0xFF3C2415),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add to cart: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
                  childAspectRatio: 0.78,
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

                  final int qty = _getQty(doc.id);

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
          // Product Image + Wishlist Icon
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageBytes != null
                    ? Image.memory(
                        imageBytes,
                        height: 92,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 92,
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

          // Title & Subtitle
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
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

          // Price Row
          Text(
            price,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E5A1C),
            ),
          ),
          const SizedBox(height: 6),

          // [ -  1  + ] Quantity Box + [ Add ] Button Row
          Row(
            children: [
              // White Rounded Quantity Stepper Box
              Expanded(
                flex: 6,
                child: Container(
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: Colors.grey.shade300, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      InkWell(
                        onTap: () => _decrementQty(docId),
                        borderRadius: BorderRadius.circular(4),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Text(
                            '-',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '$quantity',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2B1B12),
                        ),
                      ),
                      InkWell(
                        onTap: () => _incrementQty(docId),
                        borderRadius: BorderRadius.circular(4),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: Text(
                            '+',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.blueGrey,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),

              // Dark Add Button -> Stores data in Firestore 'cart' collection
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 28,
                  child: ElevatedButton(
                    onPressed: () => _addToCart(
                      productId: docId,
                      title: title,
                      sub: sub,
                      rawPrice: price,
                      imageBase64: imageBase64,
                      quantity: quantity,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3C2415),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.zero,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    child: const Text(
                      'Add',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
