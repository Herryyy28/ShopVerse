import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/models/product.dart';
import 'package:shopverse/screens/shop/product_details_screen.dart';
import 'package:shopverse/providers/cart_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shopverse/services/ai_service.dart';
import 'package:shopverse/widgets/barcode_scanner_dialog.dart';
import 'package:shopverse/widgets/premium_product_card.dart';
import 'package:shopverse/screens/shop/widgets/advanced_filter_sheet.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/widgets/custom_button.dart';
import 'package:shopverse/widgets/voice_visualizer_dialog.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;
  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Product> _filteredProducts = [];
  bool _isSearching = false;

  // Advanced Search States

  List<String> _searchHistory = [];
  List<String> _aiSuggestions = [];
  final ImagePicker _picker = ImagePicker();

  // Filter & Sort state
  String _sortBy = 'relevance';
  RangeValues _priceRange = const RangeValues(0, 1000);
  double _minRating = 0;
  bool _inStockOnly = false;
  bool _onSaleOnly = false;

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      _onSearchChanged(widget.initialQuery!);
    }
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _searchHistory = prefs.getStringList('search_history') ?? [];
    });
  }

  Future<void> _saveSearchHistory(String query) async {
    if (query.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    _searchHistory.remove(query);
    _searchHistory.insert(0, query);
    if (_searchHistory.length > 10) _searchHistory.removeLast();
    await prefs.setStringList('search_history', _searchHistory);
    setState(() {});
  }

  Future<void> _startListening() async {
    final query = await showDialog<String>(
      context: context,
      builder: (context) => const VoiceVisualizerDialog(),
    );
    if (query != null && query.isNotEmpty) {
      setState(() {
        _searchController.text = query;
        _onSearchChanged(query);
        _saveSearchHistory(query);
      });
    }
  }

  Future<void> _scanBarcode() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BarcodeScannerDialog()),
    );
    if (result != null) {
      _searchController.text = result.toString();
      _onSearchChanged(result.toString());
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      if (!mounted) return;
      // Show analyzing loader
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => const Center(
          child: CircularProgressIndicator(color: AppColors.brandRed),
        ),
      );

      final tags = await AIService.analyzeImage(image.path);
      if (mounted) Navigator.pop(context); // Close loader

      if (tags.isNotEmpty) {
        _searchController.text = tags.first;
        _onSearchChanged(tags.first);
      }
    }
  }

  // Updated Mock database for search with modern items
  static final List<Product> _allProducts = [
    Product(
      id: 'p0',
      name: 'Aura Pro Wireless Headphones - Midnight Purple',
      brand: 'AURA',
      description:
          'Experience immersive sound with active noise cancellation and 40-hour battery life.',
      price: 299.0,
      oldPrice: 349.0,
      imageUrl:
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800',
      category: 'Electronics',
      rating: 4.8,
      reviews: 1240,
    ),
    Product(
      id: 'p00',
      name: 'Chronos Classic Steel Edition',
      brand: 'CHRONOS',
      description:
          'Timeless design meets modern precision. Sapphire glass and genuine leather strap.',
      price: 185.0,
      oldPrice: 220.0,
      imageUrl:
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=800',
      category: 'Accessories',
      rating: 4.7,
      reviews: 850,
    ),
    Product(
      id: 'p000',
      name: 'Swift-Run Nitro Pro - Crimson',
      brand: 'SWIFT',
      description:
          'Ultra-lightweight running shoes with Nitro-foam technology for maximum energy return.',
      price: 120.0,
      oldPrice: 150.0,
      imageUrl:
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800',
      category: 'Footwear',
      rating: 4.9,
      reviews: 2100,
    ),
    Product(
      id: 'p0000',
      name: 'Horizon Wayfarer - Tortoise Shell',
      brand: 'HORIZON',
      description:
          'Handcrafted acetate frames with polarized lenses for 100% UV protection.',
      price: 75.0,
      oldPrice: 95.0,
      imageUrl:
          'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=800',
      category: 'Accessories',
      rating: 4.6,
      reviews: 540,
    ),
    Product(
      id: 'p1',
      name: 'Amul Taaza Milk',
      description: 'Fresh toned milk',
      price: 27.0,
      oldPrice: 30.0,
      imageUrl:
          'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=800',
      category: 'Dairy',
      unit: '500 ml',
    ),
  ];

  void _onSearchChanged(String query) async {
    setState(() {
      _isSearching = query.isNotEmpty;
    });

    if (query.isNotEmpty) {
      final parsed = AIService.parseNaturalSearchQuery(query);
      final suggestions = await AIService.getSearchSuggestions(
        parsed.cleanKeyword,
      );
      if (!mounted) return;
      setState(() {
        _aiSuggestions = suggestions;
        _filteredProducts = _allProducts.where((p) {
          final keyword = parsed.cleanKeyword.toLowerCase();
          final matchesKeyword =
              keyword.isEmpty ||
              p.name.toLowerCase().contains(keyword) ||
              p.category.toLowerCase().contains(keyword) ||
              p.description.toLowerCase().contains(keyword) ||
              p.brand.toLowerCase().contains(keyword);
          final matchesBudget =
              parsed.maxBudget == null || p.price <= parsed.maxBudget!;
          return matchesKeyword && matchesBudget;
        }).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.backgroundColor,
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: const Text('Search'),
            backgroundColor: isDark
                ? AppColors.darkBackground.withValues(alpha: 0.85)
                : AppColors.backgroundColor.withValues(alpha: 0.85),
            border: null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _startListening,
                  child: const Icon(CupertinoIcons.mic),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _scanBarcode,
                  child: const Icon(CupertinoIcons.barcode_viewfinder),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _pickImage,
                  child: const Icon(CupertinoIcons.camera),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Premium Search Bar ───────────────────────────────────────
                Container(
                  color: isDark
                      ? AppColors.darkBackground
                      : AppColors.backgroundColor,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: CupertinoSearchTextField(
                          controller: _searchController,
                          placeholder: 'Search products, brands...',
                          autofocus: true,
                          onChanged: _onSearchChanged,
                          onSubmitted: _saveSearchHistory,
                          style: TextStyle(
                            color: isDark
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                          backgroundColor: isDark
                              ? AppColors.darkSurface2
                              : AppColors.surface2,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          itemSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),

                // Filter & Sort bar (visible when searching)
                if (_isSearching)
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Row(
                      children: [
                        _buildSortButton(),
                        const SizedBox(width: 8),
                        _buildFilterButton(),
                        const SizedBox(width: 8),
                        if (_onSaleOnly ||
                            _minRating > 0 ||
                            _priceRange.start > 0 ||
                            _priceRange.end < 1000)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _priceRange = const RangeValues(0, 1000);
                                _minRating = 0;
                                _inStockOnly = false;
                                _onSaleOnly = false;
                                _sortBy = 'relevance';
                                _onSearchChanged(_searchController.text);
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.clear,
                                    size: 14,
                                    color: Colors.red,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Clear',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                if (_isSearching && _aiSuggestions.isNotEmpty)
                  _buildAISuggestions(),

                if (!_isSearching) ...[
                  if (_searchHistory.isNotEmpty) _buildSearchHistory(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        _buildFilterChip(
                          'Delivery Speed',
                          AppColors.brandRed,
                          true,
                          Icons.bolt,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Price',
                          Colors.grey[200]!,
                          false,
                          Icons.keyboard_arrow_down,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Rating',
                          Colors.grey[200]!,
                          false,
                          Icons.star_border,
                        ),
                      ],
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.trending_up,
                          color: AppColors.brandRed,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Trending Searches',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _buildTrendingSearches(),
                ],
              ],
            ),
          ),
          SliverFillRemaining(
            child: _isSearching
                ? _filteredProducts.isEmpty
                      ? _buildNoResults()
                      : _buildSearchResults()
                : _buildRecentItemsGrid(),
          ),
        ],
      ),
    );
  }

  Widget _buildAISuggestions() {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.purple, size: 16),
                SizedBox(width: 8),
                Text(
                  'AI SUGGESTIONS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
          ),
          ..._aiSuggestions.map(
            (s) => ListTile(
              leading: const Icon(
                Icons.search,
                size: 18,
                color: AppColors.textMuted,
              ),
              title: Text(s, style: const TextStyle(fontSize: 14)),
              dense: true,
              onTap: () {
                _searchController.text = s;
                _onSearchChanged(s);
                _saveSearchHistory(s);
              },
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }

  Widget _buildSearchHistory() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Searches',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              GestureDetector(
                onTap: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('search_history');
                  setState(() => _searchHistory = []);
                },
                child: const Text(
                  'Clear all',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: _searchHistory.length,
            itemBuilder: (context, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () {
                  _searchController.text = _searchHistory[i];
                  _onSearchChanged(_searchHistory[i]);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface2 : AppColors.surface2,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        size: 14,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _searchHistory[i],
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildFilterChip(
    String label,
    Color color,
    bool isSelected,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? color : color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          if (isSelected) Icon(icon, color: Colors.white, size: 16),
          if (isSelected) const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
          if (!isSelected) const SizedBox(width: 4),
          if (!isSelected) Icon(icon, color: Colors.black87, size: 16),
        ],
      ),
    );
  }

  Widget _buildTrendingSearches() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final trends = [
      {'label': 'Wireless Headphones', 'emoji': '🎧'},
      {'label': 'Smart Watches', 'emoji': '⌚'},
      {'label': 'Gaming Laptops', 'emoji': '🎮'},
      {'label': 'Skincare Sets', 'emoji': '✨'},
      {'label': 'Running Shoes', 'emoji': '👟'},
      {'label': 'Coffee Makers', 'emoji': '☕'},
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: trends.map((t) {
          return GestureDetector(
            onTap: () {
              _searchController.text = t['label']!;
              _onSearchChanged(t['label']!);
              _saveSearchHistory(t['label']!);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? AppColors.borderDark : AppColors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t['emoji']!, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text(
                    t['label']!,
                    style: TextStyle(
                      color: isDark ? Colors.white70 : AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRecentItemsGrid() {
    final width = MediaQuery.of(context).size.width;
    final cols = width > 900 ? 5 : (width > 600 ? 3 : 2);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        childAspectRatio: 0.65,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: 4,
      itemBuilder: (context, index) {
        return PremiumProductCard(product: _allProducts[index]);
      },
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              CupertinoIcons.search,
              size: 48,
              color: CupertinoColors.systemGrey,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No matches found',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 6),
          const Text(
            'Try checking for typos or using general terms',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    final width = MediaQuery.of(context).size.width;
    final cols = width > 900 ? 5 : (width > 600 ? 3 : 2);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        childAspectRatio: 0.65,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _filteredProducts.length,
      itemBuilder: (context, index) {
        return PremiumProductCard(product: _filteredProducts[index]);
      },
    );
  }

  Widget _buildSortButton() {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          builder: (context) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Sort By',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 16),
                  ...[
                    {
                      'key': 'relevance',
                      'label': 'Relevance',
                      'icon': Icons.auto_awesome,
                    },
                    {
                      'key': 'price_low',
                      'label': 'Price: Low to High',
                      'icon': Icons.arrow_upward,
                    },
                    {
                      'key': 'price_high',
                      'label': 'Price: High to Low',
                      'icon': Icons.arrow_downward,
                    },
                    {
                      'key': 'rating',
                      'label': 'Highest Rating',
                      'icon': Icons.star,
                    },
                    {
                      'key': 'newest',
                      'label': 'Newest First',
                      'icon': Icons.new_releases,
                    },
                    {
                      'key': 'discount',
                      'label': 'Highest Discount',
                      'icon': Icons.local_offer,
                    },
                  ].map((option) {
                    final isSelected = _sortBy == option['key'];
                    return ListTile(
                      leading: Icon(
                        option['icon'] as IconData,
                        color: isSelected
                            ? AppColors.brandRed
                            : AppColors.textMuted,
                        size: 20,
                      ),
                      title: Text(
                        option['label'] as String,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? AppColors.brandRed
                              : AppColors.textPrimary,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle,
                              color: AppColors.brandRed,
                            )
                          : null,
                      onTap: () {
                        setState(() {
                          _sortBy = option['key'] as String;
                          _applySortAndFilter();
                        });
                        Navigator.pop(context);
                      },
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: _sortBy != 'relevance'
              ? AppColors.brandRed.withValues(alpha: 0.1)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _sortBy != 'relevance'
                ? AppColors.brandRed
                : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sort,
              size: 14,
              color: _sortBy != 'relevance'
                  ? AppColors.brandRed
                  : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              'Sort',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: _sortBy != 'relevance'
                    ? AppColors.brandRed
                    : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    final hasFilters =
        _priceRange.start > 0 ||
        _priceRange.end < 1000 ||
        _minRating > 0 ||
        _onSaleOnly;
    return GestureDetector(
      onTap: () => _showFilterSheet(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: hasFilters
              ? AppColors.brandRed.withValues(alpha: 0.1)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasFilters ? AppColors.brandRed : Colors.grey[300]!,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.tune,
              size: 14,
              color: hasFilters ? AppColors.brandRed : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              'Filters',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: hasFilters ? AppColors.brandRed : AppColors.textPrimary,
              ),
            ),
            if (hasFilters) ...[
              const SizedBox(width: 4),
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.brandRed,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showFilterSheet() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return AdvancedFilterSheet(
          initialPriceRange: _priceRange,
          initialMinRating: _minRating,
          initialOnSaleOnly: _onSaleOnly,
          initialInStockOnly: _inStockOnly,
        );
      },
    );

    if (result != null) {
      setState(() {
        _priceRange = result['priceRange'] as RangeValues;
        _minRating = result['minRating'] as double;
        _onSaleOnly = result['onSaleOnly'] as bool;
        _inStockOnly = result['inStockOnly'] as bool;
        _applySortAndFilter();
      });
    }
  }

  void _applySortAndFilter() {
    final query = _searchController.text.toLowerCase();
    var results = _allProducts.where((p) {
      final matchesQuery =
          query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query) ||
          p.brand.toLowerCase().contains(query);
      final matchesPrice =
          p.price >= _priceRange.start && p.price <= _priceRange.end;
      final matchesRating = p.rating >= _minRating;
      final matchesSale = !_onSaleOnly || p.oldPrice > p.price;
      return matchesQuery && matchesPrice && matchesRating && matchesSale;
    }).toList();

    // Apply sort
    switch (_sortBy) {
      case 'price_low':
        results.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        results.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        results.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'discount':
        results.sort((a, b) => b.discount.compareTo(a.discount));
        break;
    }

    setState(() => _filteredProducts = results);
  }
}
