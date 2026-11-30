import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'personal_info_page.dart';
import 'address_page.dart';
import 'payment_methods_page.dart';
import 'login_page.dart';
import 'home_page.dart';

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

  static const Color bgColor = Color(0xFFF3E2C3);
  static const Color darkBrown = Color(0xFF3C2415);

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

  Future<void> _pickAndUploadProfileImage() async {
    if (docId == null) return;
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 500,
        maxHeight: 500,
        imageQuality: 70,
      );

      if (image != null) {
        final Uint8List bytes = await image.readAsBytes();
        final String encoded = base64Encode(bytes);

        await FirebaseFirestore.instance
            .collection('Register')
            .doc(docId)
            .update({'profile_image': encoded});

        if (!mounted) return;
        setState(() {
          base64Image = encoded;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile photo updated!'),
            backgroundColor: Color(0xFF2E5A1C),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update image: $e'),
          backgroundColor: Colors.red,
        ),
      );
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
      backgroundColor: bgColor,
      extendBody: true,
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: darkBrown))
          : SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 105),
                child: Column(
                  children: [
                    // Header Title
                    const Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Serif',
                        color: darkBrown,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Profile Avatar with White Border & Edit Badge
                    GestureDetector(
                      onTap: _pickAndUploadProfileImage,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 44,
                              backgroundColor: const Color(0xFFE8D5B5),
                              backgroundImage: imageBytes != null
                                  ? MemoryImage(imageBytes)
                                  : null,
                              child: imageBytes == null
                                  ? const Icon(
                                      Icons.person,
                                      size: 46,
                                      color: darkBrown,
                                    )
                                  : null,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: darkBrown,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.edit,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // User Name
                    Text(
                      name.isNotEmpty ? name : 'Guest User',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: darkBrown,
                      ),
                    ),
                    const SizedBox(height: 3),

                    // User Email
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 2),

                    // User Phone
                    Text(
                      phone,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Personal Information Option
                    _menuRow(
                      icon: Icons.person_outline_rounded,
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
                          _fetchUserData();
                        }
                      },
                    ),

                    // Addresses Option
                    _menuRow(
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

                    // Payment Methods Option
                    _menuRow(
                      icon: Icons.credit_card_rounded,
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

                    // Logout Option (Rewards & Points removed as requested)
                    _menuRow(
                      icon: Icons.logout_rounded,
                      title: 'Logout',
                      sub: 'Sign out from your account',
                      isLogout: true,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Logged out successfully'),
                            backgroundColor: darkBrown,
                          ),
                        );
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: _buildFloatingFooter(),
    );
  }

  Widget _menuRow({
    required IconData icon,
    required String title,
    required String sub,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11.0, horizontal: 4.0),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: isLogout ? const Color(0xFFFADBD8) : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 19,
                color: isLogout ? Colors.red : darkBrown,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: isLogout ? Colors.red : darkBrown,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 11,
                      color: isLogout ? Colors.red.shade300 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            if (!isLogout)
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Colors.black38,
              ),
          ],
        ),
      ),
    );
  }

  // Floating Pill-Shaped Bottom Footer
  Widget _buildFloatingFooter() {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _footerItem(
              icon: Icons.home_outlined,
              label: 'Home',
              isActive: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomePage(
                      userName: name.isNotEmpty ? name : 'Guest',
                      userEmail: email,
                    ),
                  ),
                );
              },
            ),
            _footerItem(
              icon: Icons.shopping_bag_outlined,
              label: 'Shop',
              isActive: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomePage(
                      userName: name.isNotEmpty ? name : 'Guest',
                      userEmail: email,
                    ),
                  ),
                );
              },
            ),
            _footerItem(
              icon: Icons.receipt_long_outlined,
              label: 'My Orders',
              isActive: false,
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomePage(
                      userName: name.isNotEmpty ? name : 'Guest',
                      userEmail: email,
                    ),
                  ),
                );
              },
            ),
            _footerItem(
              icon: Icons.person_rounded,
              label: 'Profile',
              isActive: true,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _footerItem({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    const Color activeColor = Color(0xFF2B1B12);
    const Color inactiveColor = Color(0xFF9E9E9E);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: isActive ? activeColor : inactiveColor),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
