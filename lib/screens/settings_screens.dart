import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../services/storage_service.dart';
import '../utils/colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

// ==========================================
// 1. PERSONAL INFORMATION SCREEN
// ==========================================
class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  State<PersonalInformationScreen> createState() => _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  final _currentUser = FirebaseAuth.instance.currentUser;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _imageUrlController = TextEditingController();
  bool _isLoading = false;
  bool _isSaving = false;
  bool _isUploadingImage = false;

  final _storageService = StorageService();
  final _picker = ImagePicker();

  Future<void> _pickAndUploadImage() async {
    if (_currentUser == null) return;
    
    // Pick an image from the gallery
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 512,
      maxHeight: 512,
    );
    if (image == null) return;

    setState(() {
      _isUploadingImage = true;
    });

    try {
      final downloadUrl = await _storageService.uploadProfileImage(_currentUser.uid, image);
      if (downloadUrl != null) {
        setState(() {
          _imageUrlController.text = downloadUrl;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile image uploaded successfully!')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload image. Please try again.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading image: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    if (_currentUser == null) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).get();
      if (doc.exists && mounted) {
        final data = doc.data();
        if (data != null) {
          _nameController.text = data['name'] ?? '';
          _phoneController.text = data['phone'] ?? '';
          _imageUrlController.text = data['profileImage'] ?? '';
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveChanges() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid).update({
        'name': name,
        'phone': _phoneController.text.trim(),
        'profileImage': _imageUrlController.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Personal information updated successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PERSONAL INFORMATION', style: TextStyle(fontSize: 14, letterSpacing: 2)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  Center(
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 55,
                          backgroundColor: AppColors.surfaceContainerHighest,
                          backgroundImage: _imageUrlController.text.isNotEmpty
                              ? NetworkImage(_imageUrlController.text)
                              : null,
                          child: _imageUrlController.text.isEmpty
                              ? const Icon(Icons.person, size: 55, color: AppColors.onSurfaceVariant)
                              : null,
                        ),
                        if (_isUploadingImage)
                          Positioned.fill(
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 3,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _isUploadingImage ? null : _pickAndUploadImage,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppColors.onSurface,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_outlined,
                                size: 16,
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomTextField(
                    controller: _nameController,
                    labelText: 'FULL NAME',
                    keyboardType: TextInputType.name,
                  ),
                  CustomTextField(
                    controller: _phoneController,
                    labelText: 'PHONE NUMBER',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 8),
                  // Email is read-only
                  AbsorbPointer(
                    child: Opacity(
                      opacity: 0.6,
                      child: CustomTextField(
                        controller: TextEditingController(text: _currentUser?.email ?? ''),
                        labelText: 'EMAIL ADDRESS (READ-ONLY)',
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  _isSaving
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                      : CustomButton(
                          text: 'SAVE CHANGES',
                          onPressed: _saveChanges,
                        ),
                ],
              ),
            ),
    );
  }
}

// ==========================================
// 2. DEFAULT ADDRESS SCREEN
// ==========================================
class DefaultAddressScreen extends StatefulWidget {
  const DefaultAddressScreen({super.key});

  @override
  State<DefaultAddressScreen> createState() => _DefaultAddressScreenState();
}

class _DefaultAddressScreenState extends State<DefaultAddressScreen> {
  final _currentUser = FirebaseAuth.instance.currentUser;
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();
  final _countryController = TextEditingController();
  bool _isLoading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadAddressData();
  }

  @override
  void dispose() {
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Future<void> _loadAddressData() async {
    if (_currentUser == null) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).get();
      if (doc.exists && mounted) {
        final data = doc.data();
        if (data != null && data['address'] != null) {
          final address = data['address'] as Map<String, dynamic>;
          _streetController.text = address['street'] ?? '';
          _cityController.text = address['city'] ?? '';
          _stateController.text = address['state'] ?? '';
          _zipController.text = address['zip'] ?? '';
          _countryController.text = address['country'] ?? '';
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading address: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveAddress() async {
    final street = _streetController.text.trim();
    final city = _cityController.text.trim();
    final state = _stateController.text.trim();
    final zip = _zipController.text.trim();
    final country = _countryController.text.trim();

    if (street.isEmpty || city.isEmpty || zip.isEmpty || country.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields (Street, City, Zip, Country)')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid).update({
        'address': {
          'street': street,
          'city': city,
          'state': state,
          'zip': zip,
          'country': country,
        }
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Default address updated successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save address: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DEFAULT ADDRESS', style: TextStyle(fontSize: 14, letterSpacing: 2)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    controller: _streetController,
                    labelText: 'STREET ADDRESS',
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _cityController,
                          labelText: 'CITY',
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: _stateController,
                          labelText: 'STATE / PROVINCE',
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _zipController,
                          labelText: 'POSTAL CODE',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: _countryController,
                          labelText: 'COUNTRY',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _isSaving
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                      : CustomButton(
                          text: 'SAVE ADDRESS',
                          onPressed: _saveAddress,
                        ),
                ],
              ),
            ),
    );
  }
}

// ==========================================
// 3. PAYMENT METHODS SCREEN
// ==========================================
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final _currentUser = FirebaseAuth.instance.currentUser;
  final _cardholderController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  
  List<dynamic> _cards = [];
  bool _isLoading = false;
  bool _isSaving = false;
  bool _showAddCardForm = false;

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  @override
  void dispose() {
    _cardholderController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _loadCards() async {
    if (_currentUser == null) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).get();
      if (doc.exists && mounted) {
        final data = doc.data();
        if (data != null && data['cards'] != null) {
          setState(() {
            _cards = data['cards'];
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading cards: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addCard() async {
    final holder = _cardholderController.text.trim();
    final number = _cardNumberController.text.trim();
    final expiry = _expiryController.text.trim();
    final cvv = _cvvController.text.trim();

    if (holder.isEmpty || number.isEmpty || expiry.isEmpty || cvv.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all card details')),
      );
      return;
    }

    if (number.length < 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid card number')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final newCard = {
      'cardholder': holder,
      'number': '**** **** **** ${number.substring(number.length - 4)}',
      'expiry': expiry,
    };

    try {
      await FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid).update({
        'cards': FieldValue.arrayUnion([newCard])
      });
      
      setState(() {
        _cards.add(newCard);
        _showAddCardForm = false;
        _cardholderController.clear();
        _cardNumberController.clear();
        _expiryController.clear();
        _cvvController.clear();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Card added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add card: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PAYMENT METHODS', style: TextStyle(fontSize: 14, letterSpacing: 2)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_showAddCardForm) ...[
                    if (_cards.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 48.0),
                          child: Text(
                            'No payment methods saved.',
                            style: TextStyle(color: AppColors.onSurfaceVariant),
                          ),
                        ),
                      )
                    else
                      ..._cards.map((card) => _buildCreditCardUI(card)),
                    const SizedBox(height: 24),
                    CustomButton(
                      text: 'ADD NEW CARD',
                      onPressed: () {
                        setState(() {
                          _showAddCardForm = true;
                        });
                      },
                    ),
                  ] else ...[
                    const Text(
                      'ADD CARD DETAILS',
                      style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12),
                    ),
                    const SizedBox(height: 24),
                    CustomTextField(
                      controller: _cardholderController,
                      labelText: 'CARDHOLDER NAME',
                    ),
                    CustomTextField(
                      controller: _cardNumberController,
                      labelText: 'CARD NUMBER',
                      keyboardType: TextInputType.number,
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            controller: _expiryController,
                            labelText: 'EXPIRY DATE (MM/YY)',
                            keyboardType: TextInputType.datetime,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: CustomTextField(
                            controller: _cvvController,
                            labelText: 'CVV',
                            keyboardType: TextInputType.number,
                            obscureText: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _isSaving
                        ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                        : Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  text: 'CANCEL',
                                  isOutlined: true,
                                  onPressed: () {
                                    setState(() {
                                      _showAddCardForm = false;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: CustomButton(
                                  text: 'SAVE CARD',
                                  onPressed: _addCard,
                                ),
                              ),
                            ],
                          ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildCreditCardUI(Map<String, dynamic> card) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.onSurface,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ONE PIECE',
                style: TextStyle(
                  color: AppColors.surface,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontSize: 14,
                ),
              ),
              const Icon(Icons.credit_card, color: AppColors.surface, size: 24),
            ],
          ),
          const SizedBox(height: 36),
          Text(
            card['number'] ?? '**** **** **** 0000',
            style: const TextStyle(
              color: AppColors.surface,
              fontSize: 18,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CARDHOLDER',
                    style: TextStyle(
                      color: AppColors.surface.withValues(alpha: 0.5),
                      fontSize: 8,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    (card['cardholder'] ?? 'NAME').toString().toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'EXPIRES',
                    style: TextStyle(
                      color: AppColors.surface.withValues(alpha: 0.5),
                      fontSize: 8,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    card['expiry'] ?? 'MM/YY',
                    style: const TextStyle(
                      color: AppColors.surface,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 4. NOTIFICATION SETTINGS SCREEN
// ==========================================
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final _currentUser = FirebaseAuth.instance.currentUser;
  
  bool _isLoading = false;
  bool _pushNotifications = false;
  bool _emailNewsletter = false;
  bool _promosOffers = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationSettings();
  }

  Future<void> _loadNotificationSettings() async {
    if (_currentUser == null) return;
    setState(() {
      _isLoading = true;
    });

    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).get();
      if (doc.exists && mounted) {
        final data = doc.data();
        if (data != null && data['notifications'] != null) {
          final notifications = data['notifications'] as Map<String, dynamic>;
          setState(() {
            _pushNotifications = notifications['push'] ?? false;
            _emailNewsletter = notifications['email'] ?? false;
            _promosOffers = notifications['promo'] ?? false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading notification settings: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _updateSetting(String key, bool value) async {
    if (_currentUser == null) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).update({
        'notifications.$key': value
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update setting: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NOTIFICATION SETTINGS', style: TextStyle(fontSize: 14, letterSpacing: 2)),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              padding: const EdgeInsets.all(24.0),
              children: [
                _buildSwitchTile(
                  'PUSH NOTIFICATIONS',
                  'Receive instant alerts about your order updates, delivery, and active sales directly on your device.',
                  _pushNotifications,
                  (value) {
                    setState(() {
                      _pushNotifications = value;
                    });
                    _updateSetting('push', value);
                  },
                ),
                const Divider(height: 32),
                _buildSwitchTile(
                  'EMAIL NEWSLETTER',
                  'Receive curated fashion recommendations, boutique lookbooks, and style edits directly to your inbox.',
                  _emailNewsletter,
                  (value) {
                    setState(() {
                      _emailNewsletter = value;
                    });
                    _updateSetting('email', value);
                  },
                ),
                const Divider(height: 32),
                _buildSwitchTile(
                  'SPECIAL PROMOS & OFFERS',
                  'Be the first to access exclusive private sales, member-only discounts, and limited edition drops.',
                  _promosOffers,
                  (value) {
                    setState(() {
                      _promosOffers = value;
                    });
                    _updateSetting('promo', value);
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildSwitchTile(String title, String description, bool value, ValueChanged<bool> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, fontSize: 12),
            ),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.onSurface,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 11, height: 1.5),
        ),
      ],
    );
  }
}
