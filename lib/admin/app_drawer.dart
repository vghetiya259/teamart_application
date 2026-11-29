import 'package:flutter/material.dart';
import '../admin/Dashboard.dart';
import 'users_page.dart';
import 'order_page.dart';
import 'admin_products_page.dart';
import 'add_products_page.dart';
import 'admin_login_page.dart';

class AppDrawer extends StatelessWidget {
  final String currentPage;
  final String? adminEmail;

  const AppDrawer({super.key, required this.currentPage, this.adminEmail});

  @override
  Widget build(BuildContext context) {
    const Color darkBrown = Color(0xFF332014);

    return Drawer(
      backgroundColor: const Color(0xFFFDF6EC),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            color: const Color(0xFFE2BE8D),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: darkBrown,
                  child: Icon(Icons.local_cafe, color: Colors.white, size: 28),
                ),
                SizedBox(height: 12),
                Text(
                  'TeaMart Admin',
                  style: TextStyle(
                    color: darkBrown,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _buildItem(
                  context,
                  icon: Icons.dashboard_outlined,
                  title: 'Dashboard',
                  page: DashboardScreen(adminEmail: adminEmail),
                  isSelected: currentPage == 'Dashboard',
                ),
                _buildItem(
                  context,
                  icon: Icons.people_outline,
                  title: 'Users Management',
                  page: const UsersPage(),
                  isSelected: currentPage == 'Users',
                ),
                _buildItem(
                  context,
                  icon: Icons.shopping_bag_outlined,
                  title: 'Orders',
                  page: const OrderPage(),
                  isSelected: currentPage == 'Orders',
                ),
                _buildItem(
                  context,
                  icon: Icons.inventory_2_outlined,
                  title: 'Products (Stock)',
                  page: const AdminProductsPage(),
                  isSelected: currentPage == 'Products',
                ),
                _buildItem(
                  context,
                  icon: Icons.add_box_outlined,
                  title: 'Add New Product',
                  page: const AddProductsPage(),
                  isSelected: currentPage == 'AddProduct',
                ),
                const Divider(height: 20, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: Colors.red,
                    size: 22,
                  ),
                  title: const Text(
                    'Logout',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.red,
                    ),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        backgroundColor: const Color(0xFFFDF6EC),
                        title: const Text(
                          'Logout',
                          style: TextStyle(
                            color: Color(0xFF4A2E18),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: const Text(
                          'Are you sure you want to logout from Admin Panel?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4A2E18),
                            ),
                            onPressed: () {
                              Navigator.pop(dialogContext);
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AdminLoginPage(),
                                ),
                                (route) => false,
                              );
                            },
                            child: const Text(
                              'Logout',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget page,
    required bool isSelected,
  }) {
    return ListTile(
      selected: isSelected,
      selectedTileColor: const Color(0x4DE2BE8D),
      leading: Icon(icon, color: const Color(0xFF4A2E18), size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF4A2E18),
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        if (!isSelected) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => page),
          );
        }
      },
    );
  }
}
