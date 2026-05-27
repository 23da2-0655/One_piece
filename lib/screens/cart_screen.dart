import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/cart_item_model.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final cartManager = LocalCartManager();

  @override
  void initState() {
    super.initState();
    cartManager.onCartUpdated = () {
      if (mounted) setState(() {});
    };
    cartManager.loadFromFirestore();
  }

  @override
  void dispose() {
    cartManager.onCartUpdated = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: 'LKR ', decimalDigits: 2);
    final cartItems = cartManager.items;

    return Scaffold(
      appBar: AppBar(
        title: Text('YOUR SELECTION 01', style: Theme.of(context).textTheme.titleMedium?.copyWith(letterSpacing: 2)),
      ),
      body: cartItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shopping_bag_outlined, size: 64, color: AppColors.surfaceContainerHighest),
                  const SizedBox(height: 16),
                  Text('Your cart is empty', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'CONTINUE SHOPPING',
                    isOutlined: true,
                    isFullWidth: false,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(24.0),
                    itemCount: cartItems.length,
                    separatorBuilder: (context, index) => const Divider(height: 48),
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 100,
                            height: 120,
                            color: AppColors.surfaceContainerLowest,
                            child: Image.network(item.product.imageUrl, fit: BoxFit.cover),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.title,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'SIZE: ${item.selectedSize}',
                                  style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  currencyFormatter.format(item.totalPrice),
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    _buildQuantityButton(Icons.remove, () {
                                      setState(() {
                                        cartManager.decrementQuantity(item);
                                      });
                                    }),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                      child: Text('${item.quantity}', style: Theme.of(context).textTheme.titleMedium),
                                    ),
                                    _buildQuantityButton(Icons.add, () {
                                      setState(() {
                                        cartManager.incrementQuantity(item);
                                      });
                                    }),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, color: AppColors.onSurfaceVariant),
                                      onPressed: () {
                                        setState(() {
                                          cartManager.removeFromCart(item);
                                      });
                                      },
                                    ),
                                  ],
                                )
                              ],
                            ),
                          )
                        ],
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(24.0),
                  color: AppColors.surfaceContainerLowest,
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Subtotal', style: Theme.of(context).textTheme.bodyMedium),
                            Text(currencyFormatter.format(cartManager.cartTotal), style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Shipping', style: Theme.of(context).textTheme.bodyMedium),
                            Text('LKR 450.00', style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text('TAX INCLUDED', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant)),
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                            Text(currencyFormatter.format(cartManager.cartTotal + 450), style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.secondary, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 24),
                        CustomButton(
                          text: 'PROCEED TO CHECKOUT',
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const CheckoutScreen()));
                          },
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
    );
  }

  Widget _buildQuantityButton(IconData icon, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.surfaceContainerHighest),
          color: AppColors.surfaceContainerLowest,
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }
}
