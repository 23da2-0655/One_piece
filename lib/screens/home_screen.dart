import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/colors.dart';
import '../utils/dummy_data.dart';
import '../models/product_model.dart';
import '../widgets/product_card.dart';
import '../widgets/shimmer_loader.dart';
import 'product_listing_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'wishlist_screen.dart';
import 'admin_dashboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isAdminUser = false;

  @override
  void initState() {
    super.initState();
    _seedDatabaseIfNeeded();
    _checkIfAdmin();
  }

  Future<void> _checkIfAdmin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    if (user.email == 'mhdmanfahath119@gmail.com') {
      if (mounted) {
        setState(() {
          _isAdminUser = true;
        });
      }
      try {
        await FirebaseFirestore.instance.collection('admins').doc(user.uid).set({
          'uid': user.uid,
          'email': 'mhdmanfahath119@gmail.com',
          'isAdmin': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        // fail silently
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

  Future<void> _seedDatabaseIfNeeded() async {
    try {
      final doc = await FirebaseFirestore.instance.collection('products').doc('p12').get();
      if (!doc.exists) {
        // Clear all old products first to ensure a completely clean, updated database
        final snapshot = await FirebaseFirestore.instance.collection('products').get();
        final batch = FirebaseFirestore.instance.batch();
        for (final d in snapshot.docs) {
          batch.delete(d.reference);
        }
        await batch.commit();

        // Seed new 12 premium boutique products
        final seedBatch = FirebaseFirestore.instance.batch();
        for (final product in DummyData.products) {
          final docRef = FirebaseFirestore.instance.collection('products').doc(product.id);
          seedBatch.set(docRef, product.toMap());
        }
        await seedBatch.commit();
      }
    } catch (e) {
      // Fail silently
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        title: Text(
          'ONE PIECE',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProductListingScreen(category: 'All')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            onPressed: () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroBanner(context),
            const SizedBox(height: 32),
            _buildCategories(context),
            const SizedBox(height: 32),
            _buildTrendingNow(context),
            const SizedBox(height: 48),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.secondary,
        unselectedItemColor: AppColors.onSurfaceVariant,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        onTap: (index) {
          if (index == 3) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
          } else if (index == 2) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => const WishlistScreen()));
          } else if (index == 1) {
             Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductListingScreen(category: 'All')));
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: 'Catalog'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Wishlist'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
      drawer: Drawer(
        child: Container(
          color: AppColors.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DrawerHeader(
                decoration: const BoxDecoration(
                  color: AppColors.onSurface,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ONE PIECE',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'CURATED BOUTIQUE FASHION',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.secondary,
                        letterSpacing: 1.5,
                        fontSize: 8,
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('HOME', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              if (_isAdminUser) ...[
                ListTile(
                  leading: const Icon(Icons.dashboard_customize_outlined, color: AppColors.secondary),
                  title: const Text('ADMIN SYSTEM', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5, color: AppColors.secondary)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
                    );
                  },
                ),
                const Divider(height: 1),
              ],
              ListTile(
                leading: const Icon(Icons.grid_view_outlined),
                title: const Text('ALL COLLECTIONS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProductListingScreen(category: 'All')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.checkroom_outlined),
                title: const Text('CASUAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProductListingScreen(category: 'Casual')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.business_center_outlined),
                title: const Text('FORMAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProductListingScreen(category: 'Formal')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.directions_run_outlined),
                title: const Text('STREETWEAR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProductListingScreen(category: 'Streetwear')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.watch_outlined),
                title: const Text('ACCESSORIES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProductListingScreen(category: 'Accessories')),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.favorite_border_outlined),
                title: const Text('MY WISHLIST', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const WishlistScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.shopping_bag_outlined),
                title: const Text('MY CART', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const CartScreen()),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.person_outline_outlined),
                title: const Text('MY PROFILE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProfileScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context) {
    return Container(
      height: 400,
      width: double.infinity,
      color: AppColors.surfaceContainer,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            'https://lh3.googleusercontent.com/aida-public/AB6AXuAQ-pXncXAleMSroVXC8CpBwSx0MoxPNsC8psafUvVnYzLO_swCJCnskUdL4KlygEIkZsI2JpVdt27Lh7axcotT6H1G6aaSHLAMpGal5eEAUk7YIKL2jZFmPHbazK9O2U25sbmUTZbAbf6MFl9p0mM2w2L-Y-29YfXJb1DsnpYMLa758BRfvA0QFnXTI4L7VekvEA1MIf3XB9NMyKSOwPAN4NROsyhzCad1StcMgFToecr2mgN_TloSQnLYwDw6T9z_mrXKj6DF23Fm',
            fit: BoxFit.cover,
            color: Colors.black.withValues(alpha: 0.3),
            colorBlendMode: BlendMode.darken,
          ),
          Positioned(
            bottom: 32,
            left: 24,
            right: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THE MONOLITH DROP',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'ESSENTIAL\nPRECISION',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProductListingScreen(category: 'Formal')),
                    );
                  },
                  child: const Text('SHOP NOW'),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCategories(BuildContext context) {
    final categories = [
      {'name': 'Casual', 'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuA-Kee1Us7lpJBnD_tiMYCvOqAd5lXy6pSY753jbqL6ZVot72pS1bmw6H1Hf9tO5RjGJ0DSM8HCUTPqdEW3rC2lToWqs0uxcXZzbvVr9ekdXZHsCw6MiPZU0YUiUclJ0XRHUpo8xAAQv6831aWRLOmqTeRog2JNZxMhqWU0vKGDd2Ti4-tYACmW0XCQYNjdcyiXDPckUm3g_ZhL4EkAyIp7jaQAYsf2P0SfTaOXLy1pBP5L_JSkHUXk4Hu4XeZwS_mJJjCL_R5Hntp7'},
      {'name': 'Formal', 'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuC_rmm6WcQPLG5KKZGaYag0aKpk8ynQy8AvBeKvWyB7-HP8cXaoOGkTiWfncg7gVrI_U6oNHOalALs53haf1I8Rsg5mhjXNwZKeVc8-W1DOCYuHOXMWlIifL1cQw7VtZBRI2ImLi1l8YnhR4b7oLBJMdMJ4REaghwKOxRHpavf1miIWWN2CKlH7z7Cl7lS_VMv-A1oCvsh3XRqNECANrGIuS1xQjDNdke25MowHKVOCHqa0zE2DiIzzVIzov9bVUGllDsCNAMJmueRG'},
      {'name': 'Streetwear', 'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuARnLzv-Nedwa8QflymjfFPM-6OPnhV8nNTPEeFNCHreYyD5JLUuBU89ngw86hm08YiBfxzj3V9N5o8xlb5rWnTAxz-ekJHXo0Y8rfOU4xVE3s1mfOa7LPN4xVZVVux6BB-Qmic13GZcrTqVs_uWrMuUfciLNTQywQmJDkBpzNPmp1pEOAcmFsyi9HTSD8DSYnVR46uDTGA_SHctRabbvL1q_lk13rFbJsBP5varyahDMdt-MFQT8tZDHvH0TnRCG6X4zW4NEBlrJN4'},
      {'name': 'Accessories', 'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCcsAY3S399hDC0B_4xb_4cZfW9UhNTwVetwk79IskKSmyep_WtONG3UdLAJVW-xip977kbaZYZP0yVuWFpvaLPxHMW5jZ1Sq9QadWdt1bKo_mJtHrE_0FSaGRQ_nGTUOS2XdUftl0NJfiWQ83nbL4Ki12kSjCmkhnf-OcaE50588hRfrHf_iZtLpmoDJv15g_ZsidZjtR0luqWBhUSKIj8Z-rolSQjVPYm1Ict-Mc3wd8F0_-QJAdh-VyN4LohFaPFAj4wF_dPlsK7'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'COLLECTIONS',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () {
                   Navigator.push(context, MaterialPageRoute(builder: (context) => const ProductListingScreen(category: 'All')));
                },
                child: Text('VIEW ALL', style: Theme.of(context).textTheme.labelSmall),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final category = categories[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => ProductListingScreen(category: category['name']!)),
                  );
                },
                child: SizedBox(
                  width: 120,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Container(
                          color: AppColors.surfaceContainerLowest,
                          child: Image.network(
                            category['image']!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category['name']!.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTrendingNow(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TRENDING NOW',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'SEASON 01 / CURATED ESSENTIALS',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 24),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('products')
                .where('isTrending', isEqualTo: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const ProductSkeletonGrid(itemCount: 2);
              }

              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return const SizedBox(
                  height: 100,
                  child: Center(
                    child: Text('No trending products at this moment.', style: TextStyle(color: AppColors.onSurfaceVariant)),
                  ),
                );
              }

              final products = docs
                  .map((doc) => Product.fromMap(doc.data() as Map<String, dynamic>, doc.id))
                  .toList();

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.6,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 24,
                ),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  return ProductCard(product: products[index]);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
