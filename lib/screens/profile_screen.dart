import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'settings_screens.dart';
import 'admin_dashboard_screen.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'order_detail_screen.dart';
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final AuthService _authService = AuthService();
  bool _isAdminUser = false;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    _checkIfAdmin();
  }

  Future<void> _checkIfAdmin() async {
    final user = _currentUser;
    if (user == null) return;
    
    if (user.email == 'mhdmanfahath119@gmail.com') {
      if (mounted) {
        setState(() {
          _isAdminUser = true;
        });
      }
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance.collection('admins').doc(user.uid).get();
      if (doc.exists && doc.data()?['isAdmin'] == true) {
        if (mounted) {
          setState(() {
            _isAdminUser = true;
          });
        }
      }
    } catch (e) {
      // fail silently
    }
  }

  Future<void> _pickAndUploadImage() async {
    if (_currentUser == null) return;
    
    final ImagePicker picker = ImagePicker();
    // Compress the image so it safely fits within Firestore's 1MB document limit
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
      maxWidth: 400,
      maxHeight: 400,
    );
    
    if (image != null) {
      if (mounted) {
        setState(() {
          _isUploadingImage = true;
        });
      }
      
      try {
        // Since we are running into CORS issues on Flutter Web with Firebase Storage,
        // we can convert this compressed image into a base64 string and save it directly 
        // to Firestore to completely bypass the Storage CORS requirements!
        final bytes = await image.readAsBytes();
        final base64String = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        
        await FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).set(
          {'profileImage': base64String}, 
          SetOptions(merge: true)
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile photo updated successfully!')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update profile: $e')),
          );
        }
      }
      
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Fallback if no user is signed in
    if (_currentUser == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('No user logged in.', style: TextStyle(color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 16),
                CustomButton(
                  text: 'GO TO LOGIN',
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (route) => false,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('PROFILE', style: Theme.of(context).textTheme.titleMedium?.copyWith(letterSpacing: 2)),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).snapshots(),
        builder: (context, snapshot) {
          String name = _currentUser.displayName ?? 'Valued Customer';
          String email = _currentUser.email ?? 'No Email';
          String memberSince = 'MEMBER';
          String profileImage = '';

          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>?;
            if (data != null) {
              name = data['name'] ?? name;
              email = data['email'] ?? email;
              profileImage = data['profileImage'] ?? '';
              
              if (data['createdAt'] != null) {
                final timestamp = data['createdAt'] as Timestamp;
                final year = timestamp.toDate().year;
                memberSince = 'MEMBER SINCE $year';
              }
            }
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.surfaceContainerHighest,
                        backgroundImage: profileImage.isNotEmpty 
                            ? (profileImage.startsWith('data:image') 
                                ? MemoryImage(base64Decode(profileImage.split(',').last)) as ImageProvider
                                : NetworkImage(profileImage))
                            : null,
                        child: _isUploadingImage 
                            ? const CircularProgressIndicator(color: AppColors.primary)
                            : (profileImage.isEmpty
                                ? const Icon(Icons.person, size: 50, color: AppColors.onSurfaceVariant)
                                : null),
                      ),
                      if (!_isUploadingImage)
                        GestureDetector(
                          onTap: _pickAndUploadImage,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(8),
                            child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name.toUpperCase(), 
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold, 
                      letterSpacing: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'PREMIUM MEMBER', 
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.secondary, 
                      letterSpacing: 2.0, 
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email, 
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    memberSince, 
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                  
                  const SizedBox(height: 48),
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('orders')
                        .where('userId', isEqualTo: _currentUser.uid)
                        .orderBy('createdAt', descending: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return _buildSection(context, 'MY ORDERS', [
                          const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
                          ),
                        ]);
                      }

                      final docs = snapshot.data?.docs ?? [];
                      if (docs.isEmpty) {
                        return _buildSection(context, 'MY ORDERS', [
                          const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Center(
                              child: Text(
                                'No orders placed yet.',
                                style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12, letterSpacing: 1),
                              ),
                            ),
                          ),
                        ]);
                      }

                      final orderTiles = <Widget>[];
                      for (int i = 0; i < docs.length; i++) {
                        final order = docs[i].data() as Map<String, dynamic>;
                        final orderId = order['orderId'] ?? '';
                        final items = order['items'] as List<dynamic>? ?? [];
                        final status = order['status'] ?? 'PROCESSING';

                        String title = 'Order';
                        String subtitle = 'Order #$orderId';

                        if (items.isNotEmpty) {
                          final firstItem = items[0] as Map<String, dynamic>;
                          final itemTitle = firstItem['title'] ?? 'Item';
                          final size = firstItem['size'] ?? '';
                          final qty = firstItem['quantity'] ?? 1;

                          title = itemTitle;
                          if (items.length > 1) {
                            title += ' + ${items.length - 1} more';
                          }

                          subtitle = 'Size: $size | Qty: $qty | Order #$orderId';
                        }

                        orderTiles.add(_buildOrderTile(context, title, subtitle, status, order));
                        if (i < docs.length - 1) {
                          orderTiles.add(const Divider(height: 1, indent: 16, endIndent: 16));
                        }
                      }

                      return _buildSection(context, 'MY ORDERS', orderTiles);
                    },
                  ),
                  
                  const SizedBox(height: 32),
                   _buildSection(context, 'SETTINGS', [
                     if (_isAdminUser)
                       _buildListTile(context, Icons.dashboard_customize_outlined, 'Admin System', () {
                         Navigator.push(
                           context,
                           MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
                         );
                       }),
                     _buildListTile(context, Icons.person_outline, 'Personal Information', () {
                       Navigator.push(
                         context,
                         MaterialPageRoute(builder: (context) => const PersonalInformationScreen()),
                       );
                     }),
                     _buildListTile(context, Icons.location_on_outlined, 'DEFAULT ADDRESS', () {
                       Navigator.push(
                         context,
                         MaterialPageRoute(builder: (context) => const DefaultAddressScreen()),
                       );
                     }),
                     _buildListTile(context, Icons.payment_outlined, 'Payment Methods', () {
                       Navigator.push(
                         context,
                         MaterialPageRoute(builder: (context) => const PaymentMethodsScreen()),
                       );
                     }),
                     _buildListTile(context, Icons.notifications_outlined, 'Notification Settings', () {
                       Navigator.push(
                         context,
                         MaterialPageRoute(builder: (context) => const NotificationSettingsScreen()),
                       );
                     }),
                  ]),
                  
                  const SizedBox(height: 48),
                  CustomButton(
                    text: 'LOGOUT',
                    isOutlined: true,
                    onPressed: () async {
                      await _authService.signOut();
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const LoginScreen()),
                          (route) => false,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        Container(
          color: AppColors.surfaceContainerLowest,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: AppColors.onSurface),
          title: Text(title, style: Theme.of(context).textTheme.bodyMedium),
          trailing: const Icon(Icons.chevron_right, color: AppColors.surfaceContainerHighest),
          onTap: onTap,
        ),
        const Divider(height: 1, indent: 16, endIndent: 16),
      ],
    );
  }

  Widget _buildOrderTile(BuildContext context, String title, String subtitle, String status, Map<String, dynamic> orderData) {
    return ListTile(
      contentPadding: const EdgeInsets.all(16),
      title: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant)),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        color: status == 'SHIPPED' ? AppColors.surfaceContainerHighest : AppColors.surfaceContainer,
        child: Text(
          status, 
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: status == 'SHIPPED' ? AppColors.secondary : AppColors.onSurfaceVariant,
          )
        ),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailScreen(orderData: orderData),
          ),
        );
      },
    );
  }
}
