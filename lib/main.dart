 import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'utils/theme.dart';
import 'utils/theme_provider.dart';
import 'screens/splash_screen.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'utils/dummy_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Optimize Firestore persistence and caching settings for high-performance production loading
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Seed the products collection immediately when the app launches!
  try {
    final doc = await FirebaseFirestore.instance.collection('products').doc('p12').get();
    if (!doc.exists) {
      // Clear any old products
      final snapshot = await FirebaseFirestore.instance.collection('products').get();
      final deleteBatch = FirebaseFirestore.instance.batch();
      for (final d in snapshot.docs) {
        deleteBatch.delete(d.reference);
      }
      await deleteBatch.commit();

      // Seed 12 new premium boutique products
      final seedBatch = FirebaseFirestore.instance.batch();
      for (final product in DummyData.products) {
        final docRef = FirebaseFirestore.instance.collection('products').doc(product.id);
        seedBatch.set(docRef, product.toMap());
      }
      await seedBatch.commit();
    }
  } catch (e) {
    // Fail silently in case of rule restrictions
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const OnePieceApp(),
    ),
  );
}

class OnePieceApp extends StatelessWidget {
  const OnePieceApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    return MaterialApp(
      title: 'ONE PIECE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: SplashScreen(),
    );
  }
}
