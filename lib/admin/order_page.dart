import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_drawer.dart';
import 'admin_profile.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  static const Color bgColor = Color(0xFFF2D6AB);
  static const Color darkBrown = Color(0xFF4A2E18);

  Map<String, dynamic>? _selectedOrder;

  Uint8List? _decodeBase64Image(String? base64Str) {
    if (base64Str == null || base64Str.isEmpty) return null;
    try {
      return base64Decode(base64Str);
    } catch (e) {
      return null;
    }
  }

  num _calculateTotal(List<dynamic> itemsList) {
    num total = 0;
    for (var item in itemsList) {
      if (item is Map<String, dynamic>) {
        total += (item['total_price'] ?? 0) as num;
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      drawer: const AppDrawer(currentPage: 'Orders'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Builder(
                    builder: (context) => IconButton(
                      icon: const Icon(Icons.menu, color: darkBrown, size: 26),
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AdminProfilePage(),
                        ),
                      );
                    },
                    child: const CircleAvatar(
                      radius: 15,
                      backgroundColor: Color(0xFFE2BE8D),
                      child: Text(
                        'A',
                        style: TextStyle(
                          color: darkBrown,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Center(
                child: Column(
                  children: const [
                    Icon(Icons.eco_rounded, color: Color(0xFF2E5A1C), size: 36),
                    Text(
                      'TeaMart',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2E5A1C),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Selected Order Details Card (shows when View is clicked)
              if (_selectedOrder != null) ...[
                _buildSelectedOrderDetailsCard(_selectedOrder!),
                const SizedBox(height: 16),
              ],

              const Text(
                'My Orders',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              const SizedBox(height: 12),

              // Firebase Firestore Orders Stream
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('orders')
                    .orderBy('order_date', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: CircularProgressIndicator(color: darkBrown),
                    );
                  }

                  if (snapshot.hasError) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: Text(
                        'Error loading orders: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Text(
                        'No orders found.',
                        style: TextStyle(
                          fontSize: 14,
                          color: darkBrown,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }

                  final orders = snapshot.data!.docs;

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: orders.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final data = orders[index].data() as Map<String, dynamic>;

                      final String orderId =
                          data['order_id']?.toString() ?? '#N/A';
                      final String dateText =
                          data['order_date_text']?.toString() ?? '';
                      final String status =
                          data['status']?.toString() ?? 'Placed';
                      final String address = data['address']?.toString() ?? '';
                      final List<dynamic> itemsList =
                          (data['items'] as List<dynamic>?) ?? [];
                      final num calculatedTotal = _calculateTotal(itemsList);

                      return _buildOrderCard(
                        orderId: 'Order $orderId',
                        date: 'Date: $dateText',
                        status: 'Status: $status',
                        total: 'Total: ₹ $calculatedTotal',
                        address: address,
                        items: itemsList,
                        onViewPressed: () {
                          setState(() {
                            _selectedOrder = data;
                          });
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedOrderDetailsCard(Map<String, dynamic> data) {
    final String orderId = data['order_id']?.toString() ?? '#N/A';
    final String dateText = data['order_date_text']?.toString() ?? 'N/A';
    final String status = data['status']?.toString() ?? 'Placed';
    final String address = data['address']?.toString() ?? 'N/A';
    final List<dynamic> itemsList = (data['items'] as List<dynamic>?) ?? [];
    final num totalAmount = _calculateTotal(itemsList);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: darkBrown.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Selected Order Details',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    _selectedOrder = null;
                  });
                },
                child: const Icon(
                  Icons.close,
                  size: 18,
                  color: Colors.redAccent,
                ),
              ),
            ],
          ),
          const Divider(height: 14),
          _detailRow('Order ID:', orderId),
          _detailRow('Date:', dateText),
          _detailRow('Status:', status),
          _detailRow('Address:', address),
          _detailRow('Total Amount:', '₹$totalAmount'),
          const SizedBox(height: 8),
          const Text(
            'Ordered Items:',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: darkBrown,
            ),
          ),
          const SizedBox(height: 6),
          ...itemsList.map((item) {
            final itemMap = item as Map<String, dynamic>;
            final String itemName = itemMap['name']?.toString() ?? 'Item';
            final int qty = (itemMap['quantity'] ?? 1) as int;
            final num price = (itemMap['price'] ?? 0) as num;
            final num itemTotal = (itemMap['total_price'] ?? 0) as num;
            final Uint8List? imgBytes = _decodeBase64Image(
              itemMap['image']?.toString(),
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  if (imgBytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.memory(
                        imgBytes,
                        width: 28,
                        height: 28,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    const Icon(Icons.eco, size: 18, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$itemName ($qty x ₹$price)',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Text(
                    '₹$itemTotal',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: darkBrown,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: darkBrown,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard({
    required String orderId,
    required String date,
    required String status,
    required String total,
    required String address,
    required List<dynamic> items,
    required VoidCallback onViewPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                orderId,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              Text(
                status,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5A442E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                date,
                style: const TextStyle(fontSize: 9.5, color: Colors.grey),
              ),
              Text(
                total,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
            ],
          ),
          if (address.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Address: $address',
              style: const TextStyle(fontSize: 9.5, color: Colors.black54),
            ),
          ],
          const Divider(height: 16),
          ...items.map((item) {
            final itemMap = item as Map<String, dynamic>;
            final String itemName = itemMap['name']?.toString() ?? 'Item';
            final int qty = (itemMap['quantity'] ?? 1) as int;
            final num itemTotal = (itemMap['total_price'] ?? 0) as num;
            final Uint8List? imgBytes = _decodeBase64Image(
              itemMap['image']?.toString(),
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  if (imgBytes != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Image.memory(
                        imgBytes,
                        width: 24,
                        height: 24,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    const Icon(Icons.eco, size: 16, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${qty}x $itemName',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Text(
                    '₹$itemTotal',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: darkBrown,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            height: 32,
            child: ElevatedButton(
              onPressed: onViewPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDEB887),
                foregroundColor: darkBrown,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: const Text(
                'View',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
