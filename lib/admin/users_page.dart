import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_drawer.dart';
import 'admin_profile.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  static const Color bgColor = Color(0xFFF2D6AB);
  static const Color darkBrown = Color(0xFF4A2E18);

  // Selected user details to show at the top
  Map<String, dynamic>? _selectedUser;

  final ScrollController _scrollController = ScrollController();

  Uint8List? _decodeBase64(String? base64Str) {
    if (base64Str == null || base64Str.isEmpty) return null;
    try {
      return base64Decode(base64Str);
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      drawer: const AppDrawer(currentPage: 'Users'),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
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

              // TeaMart Logo
              const Center(
                child: Column(
                  children: [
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
              const SizedBox(height: 16),

              // Selected User Full Details Card (User Management ni upar show thase)
              if (_selectedUser != null) ...[
                _buildSelectedUserTopCard(_selectedUser!),
                const SizedBox(height: 16),
              ],

              // Centered User Management Title
              const Center(
                child: Text(
                  'User Management',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: darkBrown,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Registered Users',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              const SizedBox(height: 10),

              // Firebase 'Register' Collection Data
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('Register')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: CircularProgressIndicator(color: darkBrown),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading users: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                        child: Text(
                          'No registered users found.',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;

                      final String fullName =
                          data['full_name']?.toString() ?? 'Unknown User';
                      final String email = data['email']?.toString() ?? 'N/A';
                      final String phone =
                          data['phone_number']?.toString() ?? 'N/A';
                      final String address =
                          data['address']?.toString() ?? 'N/A';
                      final String pincode =
                          data['pincode']?.toString() ?? 'N/A';
                      final String base64Img =
                          data['profile_image']?.toString() ?? '';
                      final String shortId =
                          'ID: #${doc.id.substring(0, doc.id.length > 6 ? 6 : doc.id.length).toUpperCase()}';

                      return _buildUserCard(
                        shortId: shortId,
                        name: fullName,
                        email: email,
                        phone: phone,
                        address: address,
                        pincode: pincode,
                        base64Image: base64Img,
                        onViewTap: () {
                          setState(() {
                            _selectedUser = {
                              'shortId': shortId,
                              'name': fullName,
                              'email': email,
                              'phone': phone,
                              'address': address,
                              'pincode': pincode,
                              'base64Image': base64Img,
                            };
                          });
                          // Smoothly scroll to top so user details are immediately visible
                          if (_scrollController.hasClients) {
                            _scrollController.animateTo(
                              0,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          }
                        },
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Top Card showing full details of selected user
  Widget _buildSelectedUserTopCard(Map<String, dynamic> user) {
    final Uint8List? imageBytes = _decodeBase64(user['base64Image']);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: darkBrown, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 6,
            offset: const Offset(0, 3),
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
                'Selected User Details',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    _selectedUser = null;
                  });
                },
                child: const Icon(Icons.close, size: 18, color: Colors.red),
              ),
            ],
          ),
          const Divider(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFFF2D6AB),
                backgroundImage: imageBytes != null
                    ? MemoryImage(imageBytes)
                    : null,
                child: imageBytes == null
                    ? const Icon(Icons.person, size: 30, color: darkBrown)
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['name'] ?? '',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: darkBrown,
                      ),
                    ),
                    Text(
                      user['shortId'] ?? '',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _detailRow('Email', user['email'] ?? 'N/A'),
          _detailRow('Phone', user['phone'] ?? 'N/A'),
          _detailRow('Address', user['address'] ?? 'N/A'),
          _detailRow('Pincode', user['pincode'] ?? 'N/A'),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 65,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 11.5,
                color: darkBrown,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 11.5, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  // Individual Registered User Card with only View button
  Widget _buildUserCard({
    required String shortId,
    required String name,
    required String email,
    required String phone,
    required String address,
    required String pincode,
    required String base64Image,
    required VoidCallback onViewTap,
  }) {
    final Uint8List? imageBytes = _decodeBase64(base64Image);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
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
              Text(
                shortId,
                style: const TextStyle(fontSize: 9, color: Colors.grey),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Customer',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(0xFFF2D6AB),
                backgroundImage: imageBytes != null
                    ? MemoryImage(imageBytes)
                    : null,
                child: imageBytes == null
                    ? const Icon(Icons.person, size: 20, color: darkBrown)
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: darkBrown,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '✉ $email',
            style: const TextStyle(fontSize: 10.5, color: Colors.black87),
          ),
          const SizedBox(height: 3),
          Text(
            '☎ $phone',
            style: const TextStyle(fontSize: 10.5, color: Colors.black87),
          ),
          const SizedBox(height: 3),
          Text(
            '📍 $address - $pincode',
            style: const TextStyle(fontSize: 10.5, color: Colors.black87),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),

          // Only View Button
          SizedBox(
            width: double.infinity,
            height: 28,
            child: ElevatedButton(
              onPressed: onViewTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFF3E0),
                foregroundColor: darkBrown,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: const Text(
                'View',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: darkBrown,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
  