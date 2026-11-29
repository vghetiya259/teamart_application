import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'shop_page.dart';

class HomePage extends StatefulWidget {
  final String userName;
  final String? userEmail;

  const HomePage({super.key, this.userName = 'Guest', this.userEmail});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  int _selectedTabIndex = 0;
  late String _displayName;

  // ============================================================
  // HERO BANNERS
  // ============================================================
  final List<Map<String, dynamic>> _heroBanners = [
    {
      'title': 'Elegance In\nEvery Bloom.',
      'subtitle': 'Premium flower teas for your soul.',
      'image': 'assets/home1.png',
    },
    {
      'title': 'The Purest\nBlends.',
      'subtitle': 'Sourced from the finest gardens.',
      'image': 'assets/home2.png',
    },
    {
      'title': 'Find Your\nPerfect Brew.',
      'subtitle': 'Freshly prepared tea for you.',
      'image': 'assets/home3.png',
    },
  ];

  // ============================================================
  // CATEGORIES DATA
  // ============================================================
  final List<Map<String, dynamic>> _categories = [
    {'title': 'Gourmet Coffee', 'image': 'assets/ec1.png'},
    {'title': 'Premium Tea', 'image': 'assets/ec2.png'},
    {'title': 'Organic Green', 'image': 'assets/ec3.png'},
  ];

  @override
  void initState() {
    super.initState();
    _displayName = widget.userName;
    if (_displayName == 'Guest' || _displayName.isEmpty) {
      _fetchLoggedInUserName();
    }
  }

  // Firebase 'Register' collection mathi user nu full_name fetch karva mate
  Future<void> _fetchLoggedInUserName() async {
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
        final data = querySnapshot.docs.first.data() as Map<String, dynamic>;
        final fetchedName = data['full_name']?.toString().trim();
        if (fetchedName != null && fetchedName.isNotEmpty) {
          setState(() {
            _displayName = fetchedName;
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching user name: $e');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3E2C3),
      extendBody: true,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: Color(0xFFF3E2C3),
          image: DecorationImage(
            image: AssetImage('assets/background.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(bottom: false, child: _buildSelectedBody()),
      ),
      bottomNavigationBar: _buildFloatingFooter(),
    );
  }

  // Selected Tab mujab screen content switch thase
  Widget _buildSelectedBody() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return const Padding(
          padding: EdgeInsets.only(bottom: 85),
          child: ShopPage(),
        );
      case 2:
        return const Center(
          child: Text(
            'My Orders',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B1B12),
            ),
          ),
        );
      case 3:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 36,
                backgroundColor: Color(0xFF3C2415),
                child: Icon(Icons.person, size: 38, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(
                _displayName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2B1B12),
                ),
              ),
              if (widget.userEmail != null && widget.userEmail!.isNotEmpty)
                Text(
                  widget.userEmail!,
                  style: const TextStyle(fontSize: 13, color: Colors.brown),
                ),
            ],
          ),
        );
      default:
        return _buildHomeContent();
    }
  }

  // ============================================================
  // FLOATING PILL-SHAPED BOTTOM NAVIGATION FOOTER
  // ============================================================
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
            _buildFooterItem(
              index: 0,
              icon: Icons.home_rounded,
              outlinedIcon: Icons.home_outlined,
              label: 'Home',
            ),
            _buildFooterItem(
              index: 1,
              icon: Icons.shopping_bag_rounded,
              outlinedIcon: Icons.shopping_bag_outlined,
              label: 'Shop',
            ),
            _buildFooterItem(
              index: 2,
              icon: Icons.receipt_long_rounded,
              outlinedIcon: Icons.receipt_long_outlined,
              label: 'My Orders',
            ),
            _buildFooterItem(
              index: 3,
              icon: Icons.person_rounded,
              outlinedIcon: Icons.person_outline_rounded,
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterItem({
    required int index,
    required IconData icon,
    required IconData outlinedIcon,
    required String label,
  }) {
    final bool isSelected = _selectedTabIndex == index;
    const Color activeColor = Color(0xFF2B1B12);
    const Color inactiveColor = Color(0xFF9E9E9E);

    return InkWell(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? icon : outlinedIcon,
              size: 24,
              color: isSelected ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HOME SCREEN MAIN SCROLL CONTENT
  // ============================================================
  Widget _buildHomeContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CENTERED WELCOME + USER NAME HEADER
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Welcome, $_displayName!',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2B1B12),
                letterSpacing: 0.3,
              ),
            ),
          ),

          const SizedBox(height: 18),

          // HERO SLIDER
          SizedBox(
            height: 175,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _heroBanners.length,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemBuilder: (context, index) {
                final banner = _heroBanners[index];

                return ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          banner['image']!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFFD9C3A5),
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 40,
                                  color: Colors.white,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withValues(alpha: 0.65),
                                Colors.black.withValues(alpha: 0.15),
                                Colors.transparent,
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  banner['title']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  banner['subtitle']!,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          // SLIDER DOTS
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_heroBanners.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: _currentPage == index ? 22 : 6,
                decoration: BoxDecoration(
                  color: _currentPage == index
                      ? const Color(0xFF2B1B12)
                      : const Color(0xFFA69888),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),

          const SizedBox(height: 22),

          // EXPLORE CATEGORIES
          const Text(
            'Explore Categories',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B1B12),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 165,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                return _newCategoryCard(category['title']!, category['image']!);
              },
            ),
          ),

          const SizedBox(height: 22),

          // TOP RATED BREWS
          const Text(
            'Top Rated Brews',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B1B12),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 225,
            child: ListView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              children: [
                _brewCard('Vanilla Tea', '₹ 150', '4.8', 'assets/rb1.png'),
                _brewCard('Chai Latte', '₹ 130', '4.7', 'assets/rb2.png'),
                _brewCard('Green Tea', '₹ 110', '4.9', 'assets/rb3.png'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CATEGORY CARD
  // ============================================================
  Widget _newCategoryCard(String title, String imagePath) {
    return Container(
      width: 165,
      margin: const EdgeInsets.only(right: 14),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                imagePath,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFE8DCCB),
                    child: const Center(
                      child: Icon(
                        Icons.local_cafe,
                        color: Color(0xFF6B4226),
                        size: 32,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2B1B12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BREW CARD
  // ============================================================
  Widget _brewCard(String name, String price, String rating, String imagePath) {
    return Container(
      width: 155,
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              imagePath,
              height: 110,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 110,
                  width: double.infinity,
                  color: const Color(0xFFE8DCCB),
                  child: const Icon(
                    Icons.local_cafe,
                    color: Color(0xFF6B4226),
                    size: 32,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Text(
            name,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B1B12),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              ...List.generate(4, (index) {
                return const Icon(Icons.star, size: 13, color: Colors.amber);
              }),
              const Icon(Icons.star_half, size: 13, color: Colors.amber),
              const SizedBox(width: 4),
              Text(
                rating,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                price,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2B1B12),
                ),
              ),
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$name added to cart'),
                      backgroundColor: const Color(0xFF3C2415),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3C2415),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Add',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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
