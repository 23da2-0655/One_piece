import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import 'cart_screen.dart';
import '../models/wishlist_model.dart';
import 'wishlist_screen.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  final wishlistManager = LocalWishlistManager();
  String selectedSize = 'M';
  final List<String> sizes = ['S', 'M', 'L', 'XL'];

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: 'LKR ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.category.toUpperCase(), style: Theme.of(context).textTheme.titleMedium?.copyWith(letterSpacing: 2)),
        actions: [
          IconButton(
            icon: Icon(
              wishlistManager.isFavorite(widget.product)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: wishlistManager.isFavorite(widget.product)
                  ? AppColors.secondary
                  : null,
            ),
            onPressed: () {
              setState(() {
                wishlistManager.toggleWishlist(widget.product);
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    wishlistManager.isFavorite(widget.product)
                        ? 'Added to wishlist'
                        : 'Removed from wishlist',
                  ),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 500,
              width: double.infinity,
              color: AppColors.surfaceContainerLowest,
              child: Image.network(
                widget.product.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currencyFormatter.format(widget.product.price),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('VAT INCLUDED', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant)),
                  const SizedBox(height: 24),
                  Text('DETAILS', style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.description,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.6,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.local_shipping_outlined, color: AppColors.secondary, size: 20),
                      const SizedBox(width: 8),
                      Text('Colombo Express Delivery: 24 Hours', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 32),
                  if (widget.product.category != 'Accessories') ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('SELECT SIZE', style: Theme.of(context).textTheme.labelSmall),
                        Text('Size Guide', style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          decoration: TextDecoration.underline,
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: sizes.map((size) {
                        final isSelected = selectedSize == size;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedSize = size;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected ? AppColors.onSurface : AppColors.surfaceContainerHighest,
                                width: isSelected ? 2 : 1,
                              ),
                              color: isSelected ? AppColors.onSurface : AppColors.surface,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              size,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: isSelected ? AppColors.surface : AppColors.onSurface,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 48),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomButton(
                text: 'ADD TO CART',
                onPressed: () {
                  LocalCartManager().addToCart(widget.product, selectedSize);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${widget.product.title} added to cart'),
                      duration: const Duration(seconds: 2),
                      action: SnackBarAction(
                        label: 'VIEW',
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen()));
                        },
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'OPEN WISHLIST',
                isOutlined: true,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const WishlistScreen()),
                  ).then((_) => setState(() {}));
                },
              )
            ],
          )
        ),
      ),
    );
  }
}
