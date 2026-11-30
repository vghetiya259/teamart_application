import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'personal_info_page.dart';
import 'address_page.dart';
import 'payment_methods_page.dart';
//import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  final String? userEmail;

  const ProfilePage({super.key, this.userEmail});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? docId;
  String name = '';
  String email = '';
  String phone = '';
  String address = '';
  String pincode = '';
  String base64Image = '';
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      QuerySnapshot querySnapshot;
      if (widget.userEmail != null && widget.userEmail!.isNotEmpty) {
        querySnapshot = await FirebaseFirestore.instance
            .collection('Register')
            .where('email', isEqualTo: widget.userEmail)
            .limit(1)
            .get();
      } else {
        querySnapshot = await FirebaseFirestore.instance
            .collection('Register')
            .limit(1)
            .get();
      }

      if (querySnapshot.docs.isNotEmpty && mounted) {
        final doc = querySnapshot.docs.first;
        final data = doc.data() as Map<String, dynamic>;

        setState(() {
          docId = doc.id;
          name = data['full_name']?.toString() ?? '';
          email = data['email']?.toString() ?? '';
          phone = data['phone_number']?.toString() ?? '';
          address = data['address']?.toString() ?? '';
          pincode = data['pincode']?.toString() ?? '';
          base64Image = data['profile_image']?.toString() ?? '';
          isLoading = false;
        });
      } else {
        if (mounted) setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint('Error fetching profile data: $e');
      if (mounted) setState(() => isLoading = false);
    }
  }

  Uint8List? _decodeBase64Image(String base64Str) {
    if (base64Str.isEmpty) return null;
    try {
      return base64Decode(base64Str);
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Uint8List? imageBytes = _decodeBase64Image(base64Image);

    return Scaffold(
      backgroundColor: const Color(0xFFF7EEDD),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4A2E2B)),
            )
          : SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Serif',
                        color: Color(0xFF3C2415),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Profile Image
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white,
                      backgroundImage: imageBytes != null
                          ? MemoryImage(imageBytes)
                          : null,
                      child: imageBytes == null
                          ? const Icon(
                              Icons.person,
                              size: 48,
                              color: Color(0xFF4A2E2B),
                            )
                          : null,
                    ),
                    const SizedBox(height: 10),

                    // User Name
                    Text(
                      name.isNotEmpty ? name : 'Guest User',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3C2415),
                      ),
                    ),
                    const SizedBox(height: 2),

                    // User Email
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 2),

                    // User Phone
                    Text(
                      phone,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Personal Information Navigation
                    _menuItem(
                      icon: Icons.person_outline,
                      title: 'Personal Information',
                      sub: 'Name, email, phone number, pincode',
                      onTap: () async {
                        if (docId == null) return;
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PersonalInfoPage(
                              docId: docId!,
                              name: name,
                              email: email,
                              phone: phone,
                              pincode: pincode,
                            ),
                          ),
                        );
                        if (updated == true) {
                          _fetchUserData(); // Firebase mathi fresh data reload karo
                        }
                      },
                    ),

                    // Addresses Navigation
                    _menuItem(
                      icon: Icons.location_on_outlined,
                      title: 'Addresses',
                      sub: 'Manage your saved address',
                      onTap: () async {
                        if (docId == null) return;
                        final updated = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddressPage(
                              docId: docId!,
                              currentAddress: address,
                            ),
                          ),
                        );
                        if (updated == true) {
                          _fetchUserData();
                        }
                      },
                    ),

                    // Payment Methods Navigation
                    _menuItem(
                      icon: Icons.credit_card,
                      title: 'Payment Methods',
                      sub: 'Cash on Delivery',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PaymentMethodsPage(),
                          ),
                        );
                      },
                    ),

                    // Logout Navigation
                    _menuItem(
                      icon: Icons.logout,
                      title: 'Logout',
                      sub: 'Sign out from your account',
                      isLogout: true,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Logged out successfully'),
                            backgroundColor: Color(0xFF4A2E2B),
                          ),
                        );
                        // Navigator.pushAndRemoveUntil(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) => const LoginPage(),
                        //   ),
                        //   (route) => false,
                        // );
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required String sub,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isLogout ? Colors.red[50] : const Color(0xFFF7EEDD),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 18,
            color: isLogout ? Colors.red : const Color(0xFF4A2E2B),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isLogout ? Colors.red : const Color(0xFF3C2415),
          ),
        ),
        subtitle: Text(
          sub,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
        ),
        trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
      ),
    );
  }
}
