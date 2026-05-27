import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';
import '../models/product_model.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../utils/dummy_data.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  
  bool _checkingAdmin = true;
  bool _isAdmin = false;
  String _authError = '';
  
  // Dashboard Metrics
  double _totalSales = 0.0;
  int _totalOrders = 0;
  int _totalProducts = 0;
  int _totalUsers = 0;

  // Search controllers
  final TextEditingController _orderSearchController = TextEditingController();
  String _orderSearchQuery = '';

  @override
  void initState() {
    super.initState();
    _checkAdminStatus();
  }

  @override
  void dispose() {
    _orderSearchController.dispose();
    super.dispose();
  }

  Future<void> _checkAdminStatus() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() {
        _checkingAdmin = false;
        _isAdmin = false;
        _authError = 'No authenticated session found. Please log in.';
      });
      return;
    }

    try {
      // Explicit email override validation:
      if (user.email == 'mhdmanfahath119@gmail.com') {
        await _firestore.collection('admins').doc(user.uid).set({
          'uid': user.uid,
          'email': 'mhdmanfahath119@gmail.com',
          'isAdmin': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
        setState(() {
          _isAdmin = true;
          _checkingAdmin = false;
        });
        _fetchAnalyticsMetrics();
        return;
      }

      // Bootstrap / auto-initialization check:
      // If the admins collection has 0 entries, we automatically promote the current user to Admin
      // to ensure the developer is never locked out of testing.
      final adminsSnapshot = await _firestore.collection('admins').limit(1).get();
      if (adminsSnapshot.docs.isEmpty) {
        await _firestore.collection('admins').doc(user.uid).set({
          'uid': user.uid,
          'email': user.email ?? 'admin@onepiece.com',
          'isAdmin': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
        setState(() {
          _isAdmin = true;
          _checkingAdmin = false;
        });
        _fetchAnalyticsMetrics();
        return;
      }

      final adminDoc = await _firestore.collection('admins').doc(user.uid).get();
      if (adminDoc.exists && adminDoc.data()?['isAdmin'] == true) {
        setState(() {
          _isAdmin = true;
          _checkingAdmin = false;
        });
        _fetchAnalyticsMetrics();
      } else {
        setState(() {
          _isAdmin = false;
          _checkingAdmin = false;
        });
      }
    } catch (e) {
      setState(() {
        _checkingAdmin = false;
        _isAdmin = false;
        _authError = 'Security Check Error: ${e.toString()}';
      });
    }
  }

  Future<void> _fetchAnalyticsMetrics() async {
    try {
      // Sum total sales & count orders
      final ordersSnapshot = await _firestore.collection('orders').get();
      double sales = 0.0;
      for (var doc in ordersSnapshot.docs) {
        final data = doc.data();
        sales += (data['totalAmount'] ?? data['total'] ?? 0.0).toDouble();
      }

      // Count products
      final productsSnapshot = await _firestore.collection('products').get();

      // Count users
      final usersSnapshot = await _firestore.collection('users').get();

      if (mounted) {
        setState(() {
          _totalSales = sales;
          _totalOrders = ordersSnapshot.docs.length;
          _totalProducts = productsSnapshot.docs.length;
          _totalUsers = usersSnapshot.docs.isNotEmpty ? usersSnapshot.docs.length : 1; // Fallback
        });
      }
    } catch (e) {
      // Fail silently
    }
  }

  Future<void> _requestAdminElevation() async {
    final user = _auth.currentUser;
    if (user == null) return;

    setState(() => _checkingAdmin = true);
    try {
      await _firestore.collection('admins').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email ?? 'admin@onepiece.com',
        'isAdmin': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
      _checkAdminStatus();
    } catch (e) {
      setState(() {
        _checkingAdmin = false;
        _authError = 'Elevation failed: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingAdmin) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.secondary),
        ),
      );
    }

    if (!_isAdmin) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: const Text('ACCESS DENIED', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ),
        body: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.lock_outline, size: 80, color: AppColors.secondary),
              const SizedBox(height: 24),
              const Text(
                'ADMINISTRATOR ACCESS ONLY',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 2),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'This section of the One Piece Boutique contains secure inventory and sales operations restricted to authorized team members.',
                style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13, height: 1.5),
                textAlign: TextAlign.center,
              ),
              if (_authError.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  _authError,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 11),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),
              CustomButton(
                text: 'ELEVATE CURRENT USER (BOOTSTRAP)',
                onPressed: _requestAdminElevation,
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'RETURN HOME',
                isOutlined: true,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('ADMIN SYSTEM', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_outlined, color: AppColors.secondary),
              tooltip: 'Sync Analytics',
              onPressed: () {
                _fetchAnalyticsMetrics();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Dashboard stats refreshed!')),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.restore_outlined, color: Colors.redAccent),
              tooltip: 'Reset Catalog',
              onPressed: () => _confirmResetDatabase(context),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'DASHBOARD'),
              Tab(text: 'INVENTORY'),
              Tab(text: 'ORDERS'),
              Tab(text: 'OFFERS & BANNERS'),
              Tab(text: 'CATEGORIES'),
            ],
            indicatorColor: AppColors.secondary,
            labelColor: AppColors.secondary,
            unselectedLabelColor: AppColors.onSurfaceVariant,
          ),
        ),
        body: TabBarView(
          children: [
            _buildDashboardTab(),
            _buildInventoryTab(),
            _buildOrdersTab(),
            _buildOffersBannersTab(),
            _buildCategoriesTab(),
          ],
        ),
      ),
    );
  }

  // 1. DASHBOARD TAB
  Widget _buildDashboardTab() {
    final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: 'LKR ', decimalDigits: 2);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ANALYTICS SUMMARY', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.3,
            children: [
              _buildMetricCard('TOTAL SALES', currencyFormatter.format(_totalSales), Icons.payments_outlined, AppColors.secondary),
              _buildMetricCard('ORDERS', _totalOrders.toString(), Icons.shopping_bag_outlined, Colors.blueAccent),
              _buildMetricCard('PRODUCTS', _totalProducts.toString(), Icons.inventory_2_outlined, Colors.tealAccent),
              _buildMetricCard('USERS', _totalUsers.toString(), Icons.people_outline, Colors.purpleAccent),
            ],
          ),
          const SizedBox(height: 32),
          const Text('RECENT ACTIVITY', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('orders').orderBy('createdAt', descending: true).limit(5).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              }

              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  color: AppColors.surfaceContainerLowest,
                  alignment: Alignment.center,
                  child: const Text('No recent transaction activity.', style: TextStyle(color: AppColors.onSurfaceVariant)),
                );
              }

              return Column(
                children: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final orderId = data['orderId'] ?? 'OP-000000';
                  final amount = (data['totalAmount'] ?? data['total'] ?? 0.0).toDouble();
                  final status = data['orderStatus'] ?? 'PENDING';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(16),
                    color: AppColors.surfaceContainerLowest,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('#$orderId', style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(status.toUpperCase(), style: TextStyle(fontSize: 10, color: _getStatusColor(status), fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Text(currencyFormatter.format(amount), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary)),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariant, letterSpacing: 1)),
              Icon(icon, color: color, size: 18),
            ],
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.5),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // 2. INVENTORY TAB
  Widget _buildInventoryTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('products').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Catalog is Empty'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _showAddEditProductDialog(context),
                  child: const Text('ADD NEW PRODUCT'),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          floatingActionButton: FloatingActionButton(
            backgroundColor: AppColors.secondary,
            onPressed: () => _showAddEditProductDialog(context),
            child: const Icon(Icons.add, color: Colors.white),
          ),
          body: ListView.separated(
            padding: const EdgeInsets.all(24.0),
            itemCount: docs.length,
            separatorBuilder: (context, index) => const Divider(height: 24),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final product = Product.fromMap(doc.data() as Map<String, dynamic>, doc.id);
              return _buildAdminProductTile(context, product);
            },
          ),
        );
      },
    );
  }

  Widget _buildAdminProductTile(BuildContext context, Product product) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: 'LKR ', decimalDigits: 2);
    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          color: AppColors.surfaceContainerLowest,
          child: Image.network(
            product.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported_outlined),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.title,
                style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
              const SizedBox(height: 4),
              Text(
                product.category.toUpperCase(),
                style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                currencyFormatter.format(product.price),
                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.edit_outlined, color: AppColors.onSurfaceVariant),
          onPressed: () => _showAddEditProductDialog(context, product: product),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
          onPressed: () => _confirmDeleteProduct(product.id),
        ),
      ],
    );
  }

  // 3. ORDERS TAB
  Widget _buildOrdersTab() {
    final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: 'LKR ', decimalDigits: 2);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _orderSearchController,
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'SEARCH BY ORDER ID...',
              hintStyle: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 11),
              prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.onSurfaceVariant),
              filled: true,
              fillColor: AppColors.surfaceContainer,
              border: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onChanged: (val) {
              setState(() {
                _orderSearchQuery = val.trim().toUpperCase();
              });
            },
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('orders').orderBy('createdAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              }

              var docs = snapshot.data?.docs ?? [];
              if (_orderSearchQuery.isNotEmpty) {
                docs = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final orderId = (data['orderId'] ?? '').toString().toUpperCase();
                  return orderId.contains(_orderSearchQuery);
                }).toList();
              }

              if (docs.isEmpty) {
                return const Center(
                  child: Text('No matching customer orders found.', style: TextStyle(color: AppColors.onSurfaceVariant)),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
                itemCount: docs.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final order = doc.data() as Map<String, dynamic>;
                  final orderId = order['orderId'] ?? '';
                  final status = (order['orderStatus'] ?? order['status'] ?? 'PENDING').toString().toUpperCase();
                  final total = (order['totalAmount'] ?? order['total'] ?? 0.0).toDouble();
                  final name = order['customerName'] ?? order['shippingAddress']?['name'] ?? 'Guest';
                  final phone = order['phoneNumber'] ?? order['shippingAddress']?['phone'] ?? 'N/A';
                  final street = order['address'] ?? order['shippingAddress']?['street'] ?? 'N/A';

                  return Container(
                    padding: const EdgeInsets.all(16),
                    color: AppColors.surfaceContainerLowest,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('ORDER #$orderId', style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                            Text(currencyFormatter.format(total), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Customer: $name ($phone)', style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                        Text('Address: $street', style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('STATUS:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            DropdownButton<String>(
                              value: ['PENDING', 'CONFIRMED', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELLED'].contains(status) ? status : 'PENDING',
                              dropdownColor: AppColors.surfaceContainerLowest,
                              underline: const SizedBox(),
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: _getStatusColor(status)),
                              items: ['PENDING', 'CONFIRMED', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'CANCELLED'].map((String val) {
                                return DropdownMenuItem<String>(
                                  value: val,
                                  child: Text(val),
                                );
                              }).toList(),
                              onChanged: (newStatus) {
                                if (newStatus != null) {
                                  _firestore.collection('orders').doc(doc.id).update({
                                    'orderStatus': newStatus,
                                    'status': newStatus,
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING':
        return Colors.amberAccent;
      case 'CONFIRMED':
        return Colors.blueAccent;
      case 'PROCESSING':
        return Colors.tealAccent;
      case 'SHIPPED':
        return Colors.purpleAccent;
      case 'DELIVERED':
        return Colors.greenAccent;
      case 'CANCELLED':
        return Colors.redAccent;
      default:
        return Colors.white;
    }
  }

  // 4. OFFERS & BANNERS TAB
  Widget _buildOffersBannersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('PROMOTIONAL COUPONS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
              IconButton(
                icon: const Icon(Icons.add_box_outlined, color: AppColors.secondary),
                onPressed: _showAddCouponDialog,
              ),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('offers').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              }

              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  color: AppColors.surfaceContainerLowest,
                  alignment: Alignment.center,
                  child: const Text('No active promo codes.', style: TextStyle(color: AppColors.onSurfaceVariant)),
                );
              }

              return Column(
                children: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final code = data['code'] ?? '';
                  final disc = data['discountPercent'] ?? 0;
                  return ListTile(
                    tileColor: AppColors.surfaceContainerLowest,
                    title: Text(code, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                    subtitle: Text('Discount: $disc%', style: const TextStyle(color: AppColors.secondary)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => _firestore.collection('offers').doc(doc.id).delete(),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('HOMEPAGE BANNERS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
              IconButton(
                icon: const Icon(Icons.add_box_outlined, color: AppColors.secondary),
                onPressed: _showAddBannerDialog,
              ),
            ],
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: _firestore.collection('banners').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              }

              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(24),
                  color: AppColors.surfaceContainerLowest,
                  alignment: Alignment.center,
                  child: const Text('No custom homepage banners loaded.', style: TextStyle(color: AppColors.onSurfaceVariant)),
                );
              }

              return Column(
                children: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final title = data['title'] ?? 'Banner';
                  return ListTile(
                    tileColor: AppColors.surfaceContainerLowest,
                    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => _firestore.collection('banners').doc(doc.id).delete(),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  // 5. CATEGORIES TAB
  Widget _buildCategoriesTab() {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.secondary,
        onPressed: _showAddCategoryDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('categories').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(
              child: Text('No categories created yet.', style: TextStyle(color: AppColors.onSurfaceVariant)),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(24.0),
            itemCount: docs.length,
            separatorBuilder: (context, index) => const Divider(height: 16),
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              final name = data['name'] ?? '';

              return ListTile(
                tileColor: AppColors.surfaceContainerLowest,
                title: Text(name.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () => _firestore.collection('categories').doc(doc.id).delete(),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Dialog & Mutator Functions
  void _showAddCouponDialog() {
    final codeController = TextEditingController();
    final discController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('NEW COUPON CODE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(controller: codeController, labelText: 'COUPON CODE (e.g. OPBOUTIQUE)'),
            const SizedBox(height: 12),
            CustomTextField(controller: discController, labelText: 'DISCOUNT % (e.g. 15)', keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            onPressed: () {
              final code = codeController.text.trim().toUpperCase();
              final disc = int.tryParse(discController.text.trim()) ?? 0;
              if (code.isNotEmpty && disc > 0) {
                _firestore.collection('offers').add({
                  'code': code,
                  'discountPercent': disc,
                  'createdAt': FieldValue.serverTimestamp(),
                });
              }
              Navigator.pop(context);
            },
            child: const Text('CREATE'),
          ),
        ],
      ),
    );
  }

  void _showAddBannerDialog() {
    final titleController = TextEditingController();
    
    Uint8List? imageBytes;
    bool isUploading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('NEW PROMO BANNER', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: isUploading ? null : () async {
                      final picker = ImagePicker();
                      final XFile? file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                      if (file != null) {
                        final bytes = await file.readAsBytes();
                        setDialogState(() {
                          imageBytes = bytes;
                        });
                      }
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imageBytes != null
                                ? Image.memory(imageBytes!, fit: BoxFit.cover)
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_a_photo_outlined, size: 36, color: AppColors.secondary.withValues(alpha: 0.8)),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'ADD BANNER PHOTO',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1.5,
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        if (isUploading)
                          Container(
                            width: double.infinity,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(color: AppColors.secondary),
                            ),
                          )
                        else if (imageBytes != null)
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit, size: 14, color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(controller: titleController, labelText: 'BANNER TITLE'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isUploading ? null : () => Navigator.pop(context),
                child: const Text('CANCEL'),
              ),
              TextButton(
                onPressed: isUploading ? null : () async {
                  final title = titleController.text.trim();
                  
                  if (title.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a banner title.')),
                    );
                    return;
                  }
                  if (imageBytes == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please add a banner photo.')),
                    );
                    return;
                  }

                  setDialogState(() {
                    isUploading = true;
                  });

                  try {
                    final storageRef = FirebaseStorage.instance
                        .ref()
                        .child('banners')
                        .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
                    
                    final uploadTask = storageRef.putData(imageBytes!);
                    final snapshot = await uploadTask;
                    final imgUrl = await snapshot.ref.getDownloadURL();

                    await _firestore.collection('banners').add({
                      'title': title,
                      'imageUrl': imgUrl,
                      'createdAt': FieldValue.serverTimestamp(),
                    });

                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      setDialogState(() {
                        isUploading = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to save banner: $e')),
                      );
                    }
                  }
                },
                child: const Text('LOAD'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddCategoryDialog() {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('NEW CATEGORY', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        content: CustomTextField(controller: nameController, labelText: 'CATEGORY NAME'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            onPressed: () {
              final name = nameController.text.trim();
              if (name.isNotEmpty) {
                _firestore.collection('categories').add({
                  'name': name,
                  'createdAt': FieldValue.serverTimestamp(),
                });
              }
              Navigator.pop(context);
            },
            child: const Text('CREATE'),
          ),
        ],
      ),
    );
  }

  void _showAddEditProductDialog(BuildContext context, {Product? product}) {
    final titleController = TextEditingController(text: product?.title ?? '');
    final priceController = TextEditingController(text: product?.price.toString() ?? '');
    final categoryController = TextEditingController(text: product?.category ?? '');
    final descController = TextEditingController(text: product?.description ?? '');

    Uint8List? imageBytes;
    bool isUploading = false;
    String currentImageUrl = product?.imageUrl ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(product == null ? 'ADD PRODUCT' : 'EDIT PRODUCT', style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: isUploading ? null : () async {
                      final picker = ImagePicker();
                      final XFile? file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                      if (file != null) {
                        final bytes = await file.readAsBytes();
                        setDialogState(() {
                          imageBytes = bytes;
                        });
                      }
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 150,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainer,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imageBytes != null
                                ? Image.memory(imageBytes!, fit: BoxFit.cover)
                                : (currentImageUrl.isNotEmpty && currentImageUrl.startsWith('http'))
                                    ? Image.network(
                                        currentImageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) => const Center(
                                          child: Icon(Icons.broken_image_outlined, size: 40, color: Colors.redAccent),
                                        ),
                                      )
                                    : Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.add_a_photo_outlined, size: 40, color: AppColors.secondary.withValues(alpha: 0.8)),
                                          const SizedBox(height: 8),
                                          const Text(
                                            'ADD PRODUCT PHOTO',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.5,
                                              color: AppColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                          ),
                        ),
                        if (isUploading)
                          Container(
                            width: double.infinity,
                            height: 150,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: CircularProgressIndicator(color: AppColors.secondary),
                            ),
                          )
                        else if (imageBytes != null || currentImageUrl.isNotEmpty)
                          Positioned(
                            right: 8,
                            bottom: 8,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit, size: 16, color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(controller: titleController, labelText: 'TITLE'),
                  const SizedBox(height: 12),
                  CustomTextField(controller: priceController, labelText: 'PRICE (LKR)', keyboardType: TextInputType.number),
                  const SizedBox(height: 12),
                  CustomTextField(controller: categoryController, labelText: 'CATEGORY (e.g. Casual, Formal)'),
                  const SizedBox(height: 12),
                  CustomTextField(controller: descController, labelText: 'DESCRIPTION'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isUploading ? null : () => Navigator.pop(context),
                child: const Text('CANCEL'),
              ),
              TextButton(
                onPressed: isUploading ? null : () async {
                  final title = titleController.text.trim();
                  final price = double.tryParse(priceController.text.trim()) ?? 0.0;
                  final cat = categoryController.text.trim();
                  final desc = descController.text.trim();

                  if (title.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a product title.')),
                    );
                    return;
                  }
                  if (price <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a valid price.')),
                    );
                    return;
                  }
                  if (cat.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a product category.')),
                    );
                    return;
                  }
                  if (imageBytes == null && currentImageUrl.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please add a product photo.')),
                    );
                    return;
                  }

                  setDialogState(() {
                    isUploading = true;
                  });

                  try {
                    String imgUrl = currentImageUrl;
                    if (imageBytes != null) {
                      final storageRef = FirebaseStorage.instance
                          .ref()
                          .child('products')
                          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
                      
                      final uploadTask = storageRef.putData(imageBytes!);
                      final snapshot = await uploadTask;
                      imgUrl = await snapshot.ref.getDownloadURL();
                    }

                    final data = {
                      'title': title,
                      'price': price,
                      'category': cat,
                      'imageUrl': imgUrl,
                      'description': desc,
                      'sizes': ['S', 'M', 'L', 'XL'],
                      'colors': ['Black', 'White'],
                      'isFeatured': true,
                      'isTrending': false,
                      'createdAt': FieldValue.serverTimestamp(),
                    };

                    if (product == null) {
                      await _firestore.collection('products').add(data);
                    } else {
                      await _firestore.collection('products').doc(product.id).update(data);
                    }

                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      setDialogState(() {
                        isUploading = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to save product: $e')),
                      );
                    }
                  }
                },
                child: Text(product == null ? 'ADD' : 'SAVE'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeleteProduct(String productId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CONFIRM DELETE'),
        content: const Text('Are you sure you want to delete this product? This action is permanent.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            onPressed: () {
              _firestore.collection('products').doc(productId).delete();
              Navigator.pop(context);
            },
            child: const Text('DELETE', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  void _confirmResetDatabase(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('RESET CATALOG'),
        content: const Text('This will clear and re-populate the standard seed boutique products.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final snapshot = await _firestore.collection('products').get();
              final batch = _firestore.batch();
              for (final d in snapshot.docs) {
                batch.delete(d.reference);
              }
              await batch.commit();

              final seedBatch = _firestore.batch();
              for (final product in DummyData.products) {
                final docRef = _firestore.collection('products').doc(product.id);
                seedBatch.set(docRef, product.toMap());
              }
              await seedBatch.commit();
            },
            child: const Text('RESET', style: TextStyle(color: AppColors.secondary)),
          ),
        ],
      ),
    );
  }
}
