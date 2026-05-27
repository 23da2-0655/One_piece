import 'package:flutter/material.dart';
import '../models/wishlist_model.dart';
import '../utils/colors.dart';
import '../widgets/product_card.dart';
import '../widgets/custom_button.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final wishlistManager = LocalWishlistManager();

  @override
  Widget build(BuildContext context) {
    final wishlistItems = wishlistManager.items;

    return Scaffold(
      appBar: AppBar(
        title: Text('MY WISHLIST', style: Theme.of(context).textTheme.titleMedium?.copyWith(letterSpacing: 2)),
      ),
      body: wishlistItems.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.favorite_border, size: 64, color: AppColors.surfaceContainerHighest),
                    const SizedBox(height: 16),
                    Text('Your wishlist is empty', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    const Text(
                      'Save items you love here to curate your exclusive lookbook.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12),
                    ),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'EXPLORE COLLECTIONS',
                      isOutlined: true,
                      isFullWidth: false,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(24.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.6,
                crossAxisSpacing: 16,
                mainAxisSpacing: 24,
              ),
              itemCount: wishlistItems.length,
              itemBuilder: (context, index) {
                return ProductCard(product: wishlistItems[index]);
              },
            ),
    );
  }
}
