import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PaymentPage extends StatefulWidget {
  final String userEmail;
  final List cartItems;
  final num grandTotal;

  const PaymentPage({
    super.key,
    required this.userEmail,
    required this.cartItems,
    required this.grandTotal,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  String _activeUserEmail = '';
  String _selectedPayment = 'Cash on Delivery';
  bool _isLoadingUser = true;
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    _fetchUserDetails();
  }

  Future<void> _fetchUserDetails() async {
    try {
      QuerySnapshot query;

      if (widget.userEmail.isNotEmpty &&
          widget.userEmail != 'guest@teamart.com') {
        query = await FirebaseFirestore.instance
            .collection('Register')
            .where('email', isEqualTo: widget.userEmail)
            .limit(1)
            .get();
      } else {
        query = await FirebaseFirestore.instance
            .collection('Register')
            .limit(1)
            .get();
      }

      if (query.docs.isNotEmpty) {
        final userData = query.docs.first.data() as Map<String, dynamic>;
        setState(() {
          _activeUserEmail = userData['email']?.toString() ?? widget.userEmail;
          _addressController.text = userData['address']?.toString() ?? '';
          _pincodeController.text = userData['pincode']?.toString() ?? '';
        });
      } else {
        setState(() {
          _activeUserEmail = widget.userEmail == 'guest@teamart.com'
              ? ''
              : widget.userEmail;
          _addressController.text = '';
          _pincodeController.text = '';
        });
      }
    } catch (e) {
      debugPrint('Error fetching user details: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingUser = false;
        });
      }
    }
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = now.hour > 12
        ? now.hour - 12
        : (now.hour == 0 ? 12 : now.hour);
    final amPm = now.hour >= 12 ? 'PM' : 'AM';
    final minute = now.minute.toString().padLeft(2, '0');
    return '${now.day} ${months[now.month - 1]} ${now.year}, $hour:$minute $amPm';
  }

  // Tamari 3rd image jevo exact "Order Confirmed - TeaMart" HTML Email send karva mate
  Future<void> _sendOrderConfirmationEmail({
    required String orderId,
    required String productNames,
    required String productQuantities,
    required String fullAddress,
  }) async {
    // Tamara EmailJS account ni IDs ahiya muko:
    const String serviceId = 'YOUR_SERVICE_ID';
    const String templateId = 'YOUR_TEMPLATE_ID';
    const String publicKey = 'YOUR_PUBLIC_KEY';

    if (serviceId == 'YOUR_SERVICE_ID' || _activeUserEmail.isEmpty) {
      debugPrint('EmailJS keys set nathi!');
      return;
    }

    final String formattedTotal = '₹${widget.grandTotal.toStringAsFixed(2)}';

    // Exact 3rd screenshot jevu HTML layout
    final String htmlBody =
        '''
<div style="font-family: Arial, sans-serif; max-width: 520px; margin: 0 auto; border: 1px solid #e2e8f0; border-radius: 12px; padding: 24px; background-color: #ffffff;">
  <h2 style="color: #0b5e20; margin-top: 0;">Order Confirmed - TeaMart</h2>
  <p style="color: #333333; font-size: 14px;">
    Thank you for shopping with <strong>TeaMart</strong>! Your $_selectedPayment order has been placed successfully.
  </p>
  <hr style="border: none; border-top: 1px solid #e2e8f0; margin: 16px 0;" />
  <p style="font-size: 14px; color: #222222; margin: 10px 0;">
    <strong>Products:</strong> $productNames
  </p>
  <p style="font-size: 14px; color: #222222; margin: 10px 0;">
    <strong>Quantities:</strong> $productQuantities
  </p>
  <p style="font-size: 14px; color: #222222; margin: 10px 0;">
    <strong>Total Payment:</strong> $formattedTotal ($_selectedPayment)
  </p>
  <p style="font-size: 14px; color: #222222; margin: 10px 0;">
    <strong>Delivery Address:</strong> $fullAddress
  </p>
  <hr style="border: none; border-top: 1px solid #e2e8f0; margin: 16px 0;" />
  <p style="font-size: 12px; color: #64748b; margin-bottom: 0;">
    We will notify you once your order is dispatched.
  </p>
</div>
''';

    try {
      final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'service_id': serviceId,
          'template_id': templateId,
          'user_id': publicKey,
          'template_params': {
            'to_email': _activeUserEmail,
            'subject': 'TeaMart Order Confirmation - $_selectedPayment',
            'order_id': orderId,
            'products': productNames,
            'quantities': productQuantities,
            'total_payment': '$formattedTotal ($_selectedPayment)',
            'delivery_address': fullAddress,
            'payment_method': _selectedPayment,
            'html_content': htmlBody,
          },
        }),
      );
      debugPrint('EmailJS Status: ${response.statusCode} - ${response.body}');
    } catch (e) {
      debugPrint('Email send error: $e');
    }
  }

  Future<void> _proceedToPayment() async {
    if (_activeUserEmail.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first to place an order!')),
      );
      return;
    }

    if (_addressController.text.trim().isEmpty ||
        _pincodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter Address and Pincode')),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final String orderId = '#${1000000 + Random().nextInt(8999999)}';
      final String formattedDate = _getFormattedDate();

      // Products ane Quantities comma-separated format ma (e.g., "sese, dtd" & "3, 3")
      final String productNames = widget.cartItems
          .map((item) => '${item['name'] ?? 'Product'}')
          .join(', ');

      final String productQuantities = widget.cartItems
          .map((item) => '${item['quantity'] ?? 1}')
          .join(', ');

      final String fullAddress =
          '${_addressController.text.trim()} - ${_pincodeController.text.trim()}';

      // 1. Firebase 'orders' collection ma order save karvo
      await FirebaseFirestore.instance.collection('orders').add({
        'order_id': orderId,
        'user_email': _activeUserEmail,
        'address': _addressController.text.trim(),
        'pincode': _pincodeController.text.trim(),
        'payment_method': _selectedPayment,
        'total_amount': widget.grandTotal,
        'status': 'PREPARING',
        'order_date_text': formattedDate,
        'order_date': FieldValue.serverTimestamp(),
        'items': widget.cartItems,
      });

      // 2. Logged-in user na mail id par Order Confirmation mail send karvo
      await _sendOrderConfirmationEmail(
        orderId: orderId,
        productNames: productNames,
        productQuantities: productQuantities,
        fullAddress: fullAddress,
      );

      // 3. Cart mathi items delete karvi
      final cartSnapshot = await FirebaseFirestore.instance
          .collection('cart')
          .where('user_email', isEqualTo: widget.userEmail)
          .get();

      for (var doc in cartSnapshot.docs) {
        await doc.reference.delete();
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Order $orderId Placed! Confirmation mail sent to $_activeUserEmail',
          ),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error placing order: $e')));
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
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
          'Payment & Checkout',
          style: TextStyle(
            color: Color(0xFF3C2415),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoadingUser
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4A2E2B)),
            )
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Delivery Details',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3C2415),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.email,
                                    size: 16,
                                    color: Color(0xFF4A2E2B),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _activeUserEmail.isNotEmpty
                                        ? _activeUserEmail
                                        : 'User not logged in',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF3C2415),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 20),
                              TextField(
                                controller: _addressController,
                                maxLines: 2,
                                style: const TextStyle(fontSize: 12),
                                decoration: InputDecoration(
                                  labelText: 'Delivery Address',
                                  hintText: 'Enter your address',
                                  labelStyle: const TextStyle(fontSize: 12),
                                  prefixIcon: const Icon(
                                    Icons.location_on,
                                    size: 18,
                                    color: Color(0xFF4A2E2B),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _pincodeController,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(fontSize: 12),
                                decoration: InputDecoration(
                                  labelText: 'Pincode',
                                  hintText: 'Enter pincode',
                                  labelStyle: const TextStyle(fontSize: 12),
                                  prefixIcon: const Icon(
                                    Icons.pin_drop,
                                    size: 18,
                                    color: Color(0xFF4A2E2B),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Order Summary',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3C2415),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: widget.cartItems.map((item) {
                              final name = item['name'] ?? 'Product';
                              final qty = item['quantity'] ?? 1;
                              final total = item['total_price'] ?? 0;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '$name  (x$qty)',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF3C2415),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '₹ $total',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF4A2E2B),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Payment Method',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3C2415),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            children: [
                              RadioListTile(
                                value: 'Cash on Delivery',
                                groupValue: _selectedPayment,
                                activeColor: const Color(0xFF4A2E2B),
                                title: const Text(
                                  'Cash on Delivery (COD)',
                                  style: TextStyle(fontSize: 13),
                                ),
                                onChanged: (val) =>
                                    setState(() => _selectedPayment = val!),
                              ),
                              const Divider(height: 1),
                              RadioListTile(
                                value: 'UPI / Online Payment',
                                groupValue: _selectedPayment,
                                activeColor: const Color(0xFF4A2E2B),
                                title: const Text(
                                  'UPI / Google Pay / PhonePe',
                                  style: TextStyle(fontSize: 13),
                                ),
                                onChanged: (val) =>
                                    setState(() => _selectedPayment = val!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Payable Amount',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          Text(
                            '₹ ${widget.grandTotal}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3C2415),
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: _isPlacingOrder ? null : _proceedToPayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A2E2B),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isPlacingOrder
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Proceed to Payment',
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
            ),
    );
  }
}

