import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/cart_item_model.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _currentUser = FirebaseAuth.instance.currentUser;
  
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();
  final _notesController = TextEditingController();

  int selectedPaymentMethod = 0; // 0 for Card, 1 for COD
  bool _isLoading = false;
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    if (_currentUser == null) return;
    
    // Set basic details from Auth
    _emailController.text = _currentUser.email ?? '';
    _nameController.text = _currentUser.displayName ?? '';

    setState(() {
      _isLoading = true;
    });

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).get();
      if (doc.exists && mounted) {
        final data = doc.data();
        if (data != null) {
          _nameController.text = data['name'] ?? _nameController.text;
          
          if (data['address'] != null) {
            final address = data['address'] as Map<String, dynamic>;
            _addressController.text = address['street'] ?? '';
            _cityController.text = address['city'] ?? '';
            _zipController.text = address['zip'] ?? '';
          }
        }
      }
    } catch (e) {
      // Fail silently for autofill, user can still type manually
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _placeOrder() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final address = _addressController.text.trim();
    final city = _cityController.text.trim();
    final zip = _zipController.text.trim();

    if (name.isEmpty || email.isEmpty || phone.isEmpty || address.isEmpty || city.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all required delivery details')),
      );
      return;
    }

    final cartManager = LocalCartManager();
    if (cartManager.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Your cart is empty!')),
      );
      return;
    }

    setState(() {
      _isPlacingOrder = true;
    });

    // Generate high-end boutique Order ID
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final shortId = timestamp.substring(timestamp.length - 6);
    final orderId = 'OP-$shortId';

    // Serialize cart items
    final itemsList = cartManager.items.map((item) {
      return {
        'title': item.product.title,
        'size': item.selectedSize,
        'price': item.product.price,
        'quantity': item.quantity,
        'imageUrl': item.product.imageUrl,
      };
    }).toList();

    final orderData = {
      // Requested flat fields
      'orderId': orderId,
      'userId': _currentUser?.uid ?? 'GUEST',
      'customerName': name,
      'phoneNumber': phone,
      'address': address,
      'city': city,
      'postalCode': zip,
      'deliveryNotes': _notesController.text.trim(),
      'cartItems': itemsList,
      'totalAmount': cartManager.cartTotal + 450,
      'deliveryFee': 450.0,
      'paymentStatus': selectedPaymentMethod == 0 ? 'PAID' : 'UNPAID',
      'orderStatus': 'PENDING',
      'createdAt': FieldValue.serverTimestamp(),

      // Backward compatibility fields
      'items': itemsList,
      'total': cartManager.cartTotal + 450,
      'paymentMethod': selectedPaymentMethod == 0 ? 'Credit Card' : 'Cash on Delivery',
      'shippingAddress': {
        'name': name,
        'email': email,
        'phone': phone,
        'street': address,
        'city': city,
        'zip': zip,
        'notes': _notesController.text.trim(),
      },
      'status': 'PENDING',
    };

    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).set(orderData);
      
      // Clear cart immediately on success
      await cartManager.clear();
      
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            title: const Text('ORDER PLACED', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            content: Text('Thank you for shopping with ONE PIECE.\nYour Order ID is $orderId.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                child: const Text('BACK TO HOME', style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to place order: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPlacingOrder = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartManager = LocalCartManager();
    final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: 'LKR ', decimalDigits: 2);
    final total = cartManager.cartTotal;
    final shipping = 450.0;

    return Scaffold(
      appBar: AppBar(
        title: Text('CHECKOUT', style: Theme.of(context).textTheme.titleMedium?.copyWith(letterSpacing: 2)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Delivery Details', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    CustomTextField(labelText: 'FULL NAME', controller: _nameController),
                    CustomTextField(labelText: 'EMAIL ADDRESS', controller: _emailController, keyboardType: TextInputType.emailAddress),
                    CustomTextField(labelText: 'PHONE NUMBER', controller: _phoneController, keyboardType: TextInputType.phone),
                    CustomTextField(labelText: 'DELIVERY ADDRESS', controller: _addressController),
                    Row(
                      children: [
                        Expanded(child: CustomTextField(labelText: 'CITY', controller: _cityController)),
                        const SizedBox(width: 16),
                        Expanded(child: CustomTextField(labelText: 'POSTAL CODE (OPTIONAL)', controller: _zipController, keyboardType: TextInputType.number)),
                      ],
                    ),
                    CustomTextField(labelText: 'DELIVERY NOTES', controller: _notesController),
                    const SizedBox(height: 32),
                    
                    Text('Payment Method', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildPaymentOption(0, 'Credit / Debit Card', 'Secure payment via Stripe gateway. All major cards accepted.', Icons.credit_card),
                    const SizedBox(height: 12),
                    _buildPaymentOption(1, 'Cash on Delivery', 'Pay in cash upon receiving your order at your doorstep.', Icons.money),
                    
                    const SizedBox(height: 32),
                    Text('Order Summary', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: AppColors.surfaceContainerLowest,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                               Text('Subtotal', style: Theme.of(context).textTheme.bodyMedium),
                               Text(currencyFormatter.format(total), style: Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                               Text('Premium Shipping', style: Theme.of(context).textTheme.bodyMedium),
                               Text(currencyFormatter.format(shipping), style: Theme.of(context).textTheme.bodyMedium),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                               Text('TOTAL', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                               Text(currencyFormatter.format(total + shipping), style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                 color: AppColors.secondary,
                                 fontWeight: FontWeight.bold,
                               )),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: AppColors.surfaceContainerHighest.withValues(alpha: 0.5),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: AppColors.onSurfaceVariant, size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'This order includes a "Bespoke" item. Expect a curated packaging experience with artisanal wax sealing.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant, height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    _isPlacingOrder
                        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                        : CustomButton(
                            text: 'PLACE ORDER',
                            onPressed: _placeOrder,
                          ),
                    const SizedBox(height: 16),
                    Center(
                      child: Text('ENCRYPTED SECURE CHECKOUT', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant, letterSpacing: 1.5)),
                    ),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPaymentOption(int index, String title, String subtitle, IconData icon) {
    bool isSelected = selectedPaymentMethod == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPaymentMethod = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: isSelected ? AppColors.onSurface : AppColors.surfaceContainerHighest, width: isSelected ? 2 : 1),
          color: AppColors.surfaceContainerLowest,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.onSurface),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant)),
                ],
              ),
            ),
            if (isSelected) const Icon(Icons.check_circle, color: AppColors.secondary),
          ],
        ),
      ),
    );
  }
}
