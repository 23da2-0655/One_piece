import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/colors.dart';
import '../widgets/product_card.dart';
import '../models/product_model.dart';
import '../widgets/shimmer_loader.dart';

class ProductListingScreen extends StatefulWidget {
  final String category;

  const ProductListingScreen({super.key, required this.category});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  late String _selectedFilter;
  String _selectedSort = 'None'; // 'None', 'LowToHigh', 'HighToLow', 'Newest'

  // Advanced filters state
  final List<String> _selectedSizes = [];
  final List<String> _selectedColors = [];
  double _maxPrice = 100000.0;

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.category;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _getProcessedProducts(List<Product> rawProducts) {
    List<Product> filtered = List.from(rawProducts);

    // 1. Filter by category
    if (_selectedFilter != 'All') {
      filtered = filtered.where((p) => p.category.toLowerCase() == _selectedFilter.toLowerCase()).toList();
    }

    // 2. Filter by search query (name / title)
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) => p.title.toLowerCase().contains(_searchQuery)).toList();
    }

    // 3. Filter by price range
    filtered = filtered.where((p) => p.price <= _maxPrice).toList();

    // 4. Filter by sizes
    if (_selectedSizes.isNotEmpty) {
      filtered = filtered.where((p) {
        return p.sizes.any((s) => _selectedSizes.contains(s));
      }).toList();
    }

    // 5. Filter by colors
    if (_selectedColors.isNotEmpty) {
      filtered = filtered.where((p) {
        return p.colors.any((c) => _selectedColors.contains(c));
      }).toList();
    }

    // 6. Sort products
    if (_selectedSort == 'LowToHigh') {
      filtered.sort((a, b) => a.price.compareTo(b.price));
    } else if (_selectedSort == 'HighToLow') {
      filtered.sort((a, b) => b.price.compareTo(a.price));
    } else if (_selectedSort == 'Newest') {
      filtered.sort((a, b) {
        if (a.isFeatured && !b.isFeatured) return -1;
        if (!a.isFeatured && b.isFeatured) return 1;
        return b.id.compareTo(a.id);
      });
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    bool hasActiveFilters = _selectedFilter != 'All' ||
        _selectedSizes.isNotEmpty ||
        _selectedColors.isNotEmpty ||
        _maxPrice < 100000.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedFilter.toUpperCase(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.sort,
              color: _selectedSort != 'None' ? AppColors.secondary : null,
            ),
            onPressed: () {
              _showSortOptions(context);
            },
          ),
          IconButton(
            icon: Icon(
              Icons.tune,
              color: hasActiveFilters ? AppColors.secondary : null,
            ),
            onPressed: () {
              _showFilterOptions(context);
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const ProductSkeletonGrid(itemCount: 6);
          }

          final docs = snapshot.data?.docs ?? [];
          final allProducts = docs
              .map((doc) => Product.fromMap(doc.data() as Map<String, dynamic>, doc.id))
              .toList();

          final processed = _getProcessedProducts(allProducts);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSearchBar(),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${processed.length} ITEMS',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (hasActiveFilters || _searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedFilter = 'All';
                            _searchQuery = '';
                            _searchController.clear();
                            _selectedSizes.clear();
                            _selectedColors.clear();
                            _maxPrice = 100000.0;
                            _selectedSort = 'None';
                          });
                        },
                        child: const Text(
                          'RESET ALL',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.secondary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      )
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: processed.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Text(
                            'No items match your active filters or query.',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.onSurfaceVariant),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.6,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 24,
                        ),
                        itemCount: processed.length,
                        itemBuilder: (context, index) {
                          return ProductCard(product: processed[index]);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'SEARCH CATALOG...',
          hintStyle: const TextStyle(color: AppColors.onSurfaceVariant, letterSpacing: 2, fontSize: 11),
          prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.onSurfaceVariant),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, size: 16, color: AppColors.onSurfaceVariant),
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: AppColors.surfaceContainer,
          border: const OutlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onChanged: (val) {
          setState(() {
            _searchQuery = val.trim().toLowerCase();
          });
        },
      ),
    );
  }

  void _showSortOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'SORT BY',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const Divider(height: 1),
              _buildSortTile('LowToHigh', 'Price: Low to High'),
              _buildSortTile('HighToLow', 'Price: High to Low'),
              _buildSortTile('Newest', 'Newest Arrivals'),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortTile(String sortValue, String displayTitle) {
    bool isSelected = _selectedSort == sortValue;
    return ListTile(
      title: Text(
        displayTitle,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected ? AppColors.onSurface : AppColors.onSurfaceVariant,
        ),
      ),
      trailing: isSelected ? const Icon(Icons.check, color: AppColors.secondary) : null,
      onTap: () {
        setState(() {
          _selectedSort = sortValue;
        });
        Navigator.pop(context);
      },
    );
  }

  void _showFilterOptions(BuildContext context) {
    final categories = ['All', 'Men', 'Women', 'Oversized', 'Hoodies', 'T-Shirts', 'Jeans', 'Shoes', 'Accessories', 'Casual', 'Formal', 'Streetwear'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'FILTER BY',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('CATEGORY', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: categories.map((cat) {
                        bool isSel = _selectedFilter == cat;
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              _selectedFilter = cat;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            color: isSel ? AppColors.onSurface : AppColors.surfaceContainerLowest,
                            child: Text(
                              cat.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isSel ? AppColors.surface : AppColors.onSurface,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Text('PRICE RANGE (LKR)', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                    Slider(
                      value: _maxPrice,
                      min: 1000,
                      max: 100000,
                      divisions: 99,
                      activeColor: AppColors.secondary,
                      inactiveColor: AppColors.surfaceContainerHighest,
                      label: 'LKR ${_maxPrice.toStringAsFixed(0)}',
                      onChanged: (val) {
                        setModalState(() {
                          _maxPrice = val;
                        });
                      },
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('LKR 1,000', style: TextStyle(fontSize: 10, color: AppColors.onSurfaceVariant)),
                        Text('UP TO LKR ${_maxPrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('SIZES', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: ['S', 'M', 'L', 'XL'].map((size) {
                        bool isSel = _selectedSizes.contains(size);
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              if (isSel) {
                                _selectedSizes.remove(size);
                              } else {
                                _selectedSizes.add(size);
                              }
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            color: isSel ? AppColors.onSurface : AppColors.surfaceContainerLowest,
                            child: Text(
                              size,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSel ? AppColors.surface : AppColors.onSurface,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Text('COLORS', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: ['Black', 'White', 'Gold', 'Silver'].map((color) {
                        bool isSel = _selectedColors.contains(color);
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              if (isSel) {
                                _selectedColors.remove(color);
                              } else {
                                _selectedColors.add(color);
                              }
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            color: isSel ? AppColors.onSurface : AppColors.surfaceContainerLowest,
                            child: Text(
                              color,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSel ? AppColors.surface : AppColors.onSurface,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () {
                              setModalState(() {
                                _selectedFilter = 'All';
                                _selectedSizes.clear();
                                _selectedColors.clear();
                                _maxPrice = 100000.0;
                              });
                            },
                            child: const Text('RESET', style: TextStyle(color: AppColors.onSurfaceVariant, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {});
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.secondary,
                              foregroundColor: Colors.white,
                              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                            ),
                            child: const Text('APPLY FILTERS'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
