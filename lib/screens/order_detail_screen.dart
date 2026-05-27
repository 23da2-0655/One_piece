import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/colors.dart';

class OrderDetailScreen extends StatelessWidget {
  final Map<String, dynamic> orderData;

  const OrderDetailScreen({super.key, required this.orderData});

  @override
  Widget build(BuildContext context) {
    final orderId = orderData['orderId'] ?? '';
    final items = orderData['items'] as List<dynamic>? ?? [];
    final total = (orderData['total'] ?? 0.0).toDouble();
    final paymentMethod = orderData['paymentMethod'] ?? 'Cash on Delivery';
    final paymentStatus = orderData['paymentStatus'] ?? 'UNPAID';
    final orderStatus = orderData['orderStatus'] ?? orderData['status'] ?? 'PENDING';
    final shippingAddress = orderData['shippingAddress'] as Map<String, dynamic>? ?? {};
    final createdAt = orderData['createdAt'] as Timestamp?;
    
    final name = shippingAddress['name'] ?? '';
    final email = shippingAddress['email'] ?? '';
    final phone = shippingAddress['phone'] ?? '';
    final street = shippingAddress['street'] ?? '';
    final city = shippingAddress['city'] ?? '';
    final zip = shippingAddress['zip'] ?? '';
    final notes = shippingAddress['notes'] ?? 'No delivery notes.';

    final currencyFormatter = NumberFormat.currency(locale: 'en_US', symbol: 'LKR ', decimalDigits: 2);
    final dateStr = createdAt != null ? DateFormat('MMMM dd, yyyy - hh:mm a').format(createdAt.toDate()) : 'Recent';

    return Scaffold(
      appBar: AppBar(
        title: Text('ORDER DETAILS', style: Theme.of(context).textTheme.titleMedium?.copyWith(letterSpacing: 2)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order metadata header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ORDER ID', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.onSurfaceVariant, letterSpacing: 1.5)),
                      const SizedBox(height: 4),
                      Text('#$orderId', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: AppColors.surfaceContainerHighest,
                    child: Text(
                      orderStatus.toString().toUpperCase(),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1.5, color: AppColors.secondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(dateStr, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant)),
              const Divider(height: 32),

              // Visual Stepper for tracking
              Text('SHIPMENT TRACKING', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 24),
              _buildTrackingStepper(context, orderStatus.toString().toUpperCase()),
              const Divider(height: 48),

              // Delivery details
              Text('DELIVERY DETAILS', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                width: double.infinity,
                color: AppColors.surfaceContainerLowest,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Recipient', name),
                    _buildDetailRow('Phone', phone),
                    _buildDetailRow('Email', email),
                    _buildDetailRow('Address', '$street, $city, $zip'),
                    const SizedBox(height: 12),
                    const Text('Delivery Notes:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5, color: AppColors.onSurface)),
                    const SizedBox(height: 4),
                    Text(
                      notes,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant, height: 1.5),
                    ),
                  ],
                ),
              ),
              const Divider(height: 48),

              // Items Ordered
              Text('ITEMS ORDERED', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (context, index) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  final item = items[index] as Map<String, dynamic>;
                  final itemTitle = item['title'] ?? 'Item';
                  final size = item['size'] ?? 'M';
                  final price = (item['price'] ?? 0.0).toDouble();
                  final qty = item['quantity'] ?? 1;
                  final imageUrl = item['imageUrl'] ?? '';

                  return Row(
                    children: [
                      Container(
                        width: 60,
                        height: 80,
                        color: AppColors.surfaceContainerHighest,
                        child: imageUrl.isNotEmpty
                            ? Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.shopping_bag_outlined))
                            : const Icon(Icons.shopping_bag_outlined),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(itemTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.5)),
                            const SizedBox(height: 4),
                            Text('Size: $size | Qty: $qty', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant)),
                          ],
                        ),
                      ),
                      Text(currencyFormatter.format(price * qty), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  );
                },
              ),
              const Divider(height: 48),

              // Summary card
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.surfaceContainerLowest,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Payment Method', style: Theme.of(context).textTheme.bodyMedium),
                        Text(paymentMethod, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Payment Status', style: Theme.of(context).textTheme.bodyMedium),
                        Text(
                          paymentStatus,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: paymentStatus == 'PAID' ? Colors.green : AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('TOTAL AMOUNT', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                        Text(
                          currencyFormatter.format(total),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.secondary, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12, color: AppColors.onSurface)),
          ),
        ],
      ),
    );
  }

  Widget _buildTrackingStepper(BuildContext context, String currentStatus) {
    final statusSteps = ['PENDING', 'PROCESSING', 'SHIPPED', 'DELIVERED'];
    int currentIndex = statusSteps.indexOf(currentStatus);
    if (currentIndex == -1) currentIndex = 0; // Default to pending

    return Row(
      children: List.generate(statusSteps.length, (index) {
        bool isCompleted = index <= currentIndex;
        bool isActive = index == currentIndex;
        String stepLabel = statusSteps[index];

        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 2,
                      color: index == 0
                          ? Colors.transparent
                          : (isCompleted ? AppColors.secondary : AppColors.surfaceContainerHighest),
                    ),
                  ),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isActive
                          ? AppColors.secondary
                          : (isCompleted ? AppColors.onSurface : AppColors.surfaceContainerLowest),
                      border: Border.all(
                        color: isCompleted ? AppColors.onSurface : AppColors.surfaceContainerHighest,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: isCompleted && !isActive
                          ? const Icon(Icons.check, size: 12, color: Colors.white)
                          : Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isActive ? Colors.white : Colors.transparent,
                              ),
                            ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 2,
                      color: index == statusSteps.length - 1
                          ? Colors.transparent
                          : (index < currentIndex ? AppColors.secondary : AppColors.surfaceContainerHighest),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                stepLabel,
                style: TextStyle(
                  fontSize: 8,
                  fontWeight: isCompleted ? FontWeight.bold : FontWeight.normal,
                  color: isCompleted ? AppColors.onSurface : AppColors.onSurfaceVariant,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
