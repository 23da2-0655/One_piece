import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'product_model.dart';

class CartItem {
  final Product product;
  int quantity;
  final String selectedSize;

  CartItem({
    required this.product,
    this.quantity = 1,
    required this.selectedSize,
  });

  double get totalPrice => product.price * quantity;

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'productName': product.title,
      'productImage': product.imageUrl,
      'productPrice': product.price,
      'quantity': quantity,
      'totalPrice': totalPrice,
      'selectedSize': selectedSize,
      'category': product.category,
      'description': product.description,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: Product(
        id: map['productId'] ?? '',
        title: map['productName'] ?? map['title'] ?? '',
        description: map['description'] ?? '',
        price: (map['productPrice'] ?? map['price'] ?? 0.0).toDouble(),
        imageUrl: map['productImage'] ?? map['imageUrl'] ?? '',
        category: map['category'] ?? '',
      ),
      quantity: map['quantity'] ?? 1,
      selectedSize: map['selectedSize'] ?? 'M',
    );
  }
}

// Complete Cart Controller with real-time Firestore synchronization
class LocalCartManager {
  static final LocalCartManager _instance = LocalCartManager._internal();
  factory LocalCartManager() => _instance;
  LocalCartManager._internal() {
    // Listen to Auth state changes to setup real-time listener automatically
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _setupRealtimeListener(user.uid);
      } else {
        _cancelListener();
        items.clear();
        onCartUpdated?.call();
      }
    });
  }

  List<CartItem> items = [];
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  
  StreamSubscription<QuerySnapshot>? _cartSubscription;
  VoidCallback? onCartUpdated;

  void _setupRealtimeListener(String userId) {
    _cartSubscription?.cancel();
    _cartSubscription = _db
        .collection('cart')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .listen((snapshot) {
      items = snapshot.docs.map((doc) {
        final data = doc.data();
        return CartItem.fromMap(data);
      }).toList();
      onCartUpdated?.call();
    }, onError: (e) {
      debugPrint('Error listening to cart changes: $e');
    });
  }

  void _cancelListener() {
    _cartSubscription?.cancel();
    _cartSubscription = null;
  }

  Future<void> loadFromFirestore() async {
    final user = _auth.currentUser;
    if (user == null) return;
    _setupRealtimeListener(user.uid);
  }

  Future<void> addToCart(Product product, String size) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docId = '${user.uid}_${product.id}_$size';
    final docRef = _db.collection('cart').doc(docId);

    try {
      final doc = await docRef.get();
      if (doc.exists) {
        final existingQty = doc.data()?['quantity'] ?? 1;
        final newQty = existingQty + 1;
        await docRef.update({
          'quantity': newQty,
          'totalPrice': product.price * newQty,
        });
      } else {
        await docRef.set({
          'userId': user.uid,
          'productId': product.id,
          'productName': product.title,
          'productImage': product.imageUrl,
          'productPrice': product.price,
          'quantity': 1,
          'totalPrice': product.price,
          'selectedSize': size,
          'category': product.category,
          'description': product.description,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('Error adding to cart: $e');
    }
  }

  Future<void> removeFromCart(CartItem item) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docId = '${user.uid}_${item.product.id}_${item.selectedSize}';
    try {
      await _db.collection('cart').doc(docId).delete();
    } catch (e) {
      debugPrint('Error removing from cart: $e');
    }
  }
  
  Future<void> incrementQuantity(CartItem item) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docId = '${user.uid}_${item.product.id}_${item.selectedSize}';
    final docRef = _db.collection('cart').doc(docId);

    try {
      final newQty = item.quantity + 1;
      await docRef.update({
        'quantity': newQty,
        'totalPrice': item.product.price * newQty,
      });
    } catch (e) {
      debugPrint('Error incrementing quantity: $e');
    }
  }
  
  Future<void> decrementQuantity(CartItem item) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docId = '${user.uid}_${item.product.id}_${item.selectedSize}';
    final docRef = _db.collection('cart').doc(docId);

    try {
      if (item.quantity > 1) {
        final newQty = item.quantity - 1;
        await docRef.update({
          'quantity': newQty,
          'totalPrice': item.product.price * newQty,
        });
      } else {
        await docRef.delete();
      }
    } catch (e) {
      debugPrint('Error decrementing quantity: $e');
    }
  }

  double get cartTotal {
    return items.fold(0, (total, item) => total + item.totalPrice);
  }
  
  void clearLocal() {
    items.clear();
  }

  Future<void> clear() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _db.collection('cart').where('userId', isEqualTo: user.uid).get();
      final batch = _db.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error clearing cart: $e');
    }
  }
}
