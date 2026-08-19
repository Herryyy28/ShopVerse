import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:shopverse/models/product.dart';
import 'package:shopverse/providers/product_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';

class BulkImportScreen extends StatefulWidget {
  const BulkImportScreen({super.key});

  @override
  State<BulkImportScreen> createState() => _BulkImportScreenState();
}

class _AddProductPreview extends StatelessWidget {
  final Product product;
  const _AddProductPreview({required this.product});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: isDark ? AppColors.darkSurface2 : Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isDark ? AppColors.borderDark : Colors.grey[200]!,
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey[100],
          backgroundImage: product.imageUrl.isNotEmpty
              ? NetworkImage(product.imageUrl)
              : null,
          child: product.imageUrl.isEmpty
              ? const Icon(Icons.shopping_bag_outlined)
              : null,
        ),
        title: Text(
          product.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: Text(
          '₹${product.price.toInt()} • ${product.category} • Brand: ${product.brand}',
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Qty: ${product.stock}',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _BulkImportScreenState extends State<BulkImportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // State variables for DummyJSON
  final TextEditingController _limitController = TextEditingController(
    text: '30',
  );
  bool _isFetchingDummy = false;

  // Loaded list
  List<Product> _parsedProducts = [];
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  // ── Fetch from DummyJSON API ──────────────────────────────────────────────
  Future<void> _fetchFromDummyJSON() async {
    setState(() {
      _isFetchingDummy = true;
      _errorMessage = null;
      _parsedProducts = [];
    });

    try {
      final limit = int.tryParse(_limitController.text.trim()) ?? 30;
      final url = 'https://dummyjson.com/products?limit=$limit';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);
        final list = decodedData['products'] as List;

        final List<Product> mappedProducts = list.map((item) {
          final double priceVal = (item['price'] ?? 0.0).toDouble();
          final double discountPct = (item['discountPercentage'] ?? 0.0)
              .toDouble();
          final double mrpVal = priceVal / (1.0 - (discountPct / 100.0));

          // Capitalize first letter of category
          String cat = item['category'] ?? 'Grocery';
          if (cat.isNotEmpty) {
            cat = cat[0].toUpperCase() + cat.substring(1);
          }

          final tagsList = (item['tags'] is List)
              ? List<String>.from(item['tags'])
              : <String>[];

          return Product(
            id: 'dummy_${item['id']}_${DateTime.now().millisecondsSinceEpoch}',
            name: item['title'] ?? 'Unnamed Product',
            brand: item['brand'] ?? 'ShopVerse',
            description: item['description'] ?? 'No description provided.',
            price: priceVal,
            oldPrice: mrpVal,
            imageUrl: item['thumbnail'] ?? '',
            images: item['images'] != null
                ? List<String>.from(item['images'])
                : [],
            category: cat,
            rating: (item['rating'] ?? 4.5).toDouble(),
            reviews: item['stock'] != null ? item['stock'] * 2 : 150,
            isVeg: true,
            unit: '1 unit',
            stock: item['stock'] ?? 50,
            sku: item['sku'] ?? 'SKU-${item['id']}',
            lowStockThreshold: 5,
            subcategory: item['category'] ?? '',
            isFeatured: false,
            isBestSeller: (item['rating'] ?? 0) > 4.7,
            isNew: true,
            tags: tagsList,
            deliveryInfo:
                item['shippingInformation'] ?? 'Standard Delivery (2-4 days)',
            returnPolicy: item['returnPolicy'] ?? '7 Days Return Policy',
            warranty: item['warrantyInformation'] ?? 'No Warranty',
          );
        }).toList();

        setState(() {
          _parsedProducts = mappedProducts;
        });
      } else {
        throw Exception("Failed with status code: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Failed to fetch from DummyJSON: $e";
      });
    } finally {
      setState(() {
        _isFetchingDummy = false;
      });
    }
  }

  // ── Import JSON Local File ────────────────────────────────────────────────
  Future<void> _importLocalJSON() async {
    setState(() {
      _errorMessage = null;
      _parsedProducts = [];
    });

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.single.path != null) {
        final file = result.single;
        final fileBytes = io.File(file.path!).readAsBytesSync();

        String content = '';
        if (fileBytes != null) {
          content = utf8.decode(fileBytes);
        } else {
          final ioFile = io.File(file.path!);
          content = await ioFile.readAsString();
        }

        final decoded = jsonDecode(content);
        if (decoded is! List) {
          throw Exception("JSON root must be an Array of product objects");
        }

        final List<Product> list = decoded.map<Product>((item) {
          final name = item['name'] ?? 'Unnamed Product';
          return Product(
            id: 'json_${DateTime.now().millisecondsSinceEpoch}_${name.hashCode}',
            name: name,
            brand: item['brand'] ?? 'ShopVerse',
            description: item['description'] ?? 'No description provided',
            price: double.tryParse(item['price']?.toString() ?? '0.0') ?? 0.0,
            oldPrice:
                double.tryParse(
                  item['originalPrice']?.toString() ??
                      item['oldPrice']?.toString() ??
                      '0.0',
                ) ??
                0.0,
            imageUrl:
                item['imageUrl'] ??
                item['thumbnail'] ??
                'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800',
            images: item['images'] != null
                ? List<String>.from(item['images'])
                : [],
            category: item['category'] ?? 'Grocery',
            subcategory: item['subcategory'] ?? '',
            stock: int.tryParse(item['stock']?.toString() ?? '50') ?? 50,
            sku: item['sku'] ?? '',
            tags: item['tags'] != null ? List<String>.from(item['tags']) : [],
            deliveryInfo:
                item['deliveryInfo'] ?? 'Standard Delivery (2-4 days)',
            returnPolicy: item['returnPolicy'] ?? '7 Days Return Policy',
            warranty: item['warranty'] ?? 'No Warranty',
          );
        }).toList();

        setState(() {
          _parsedProducts = list;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Failed to parse JSON file: $e";
      });
    }
  }

  // ── Import CSV Local File ─────────────────────────────────────────────────
  Future<void> _importLocalCSV() async {
    setState(() {
      _errorMessage = null;
      _parsedProducts = [];
    });

    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null && result.single.path != null) {
        final file = result.single;
        final fileBytes = io.File(file.path!).readAsBytesSync();

        String content = '';
        if (fileBytes != null) {
          content = utf8.decode(fileBytes);
        } else {
          final ioFile = io.File(file.path!);
          content = await ioFile.readAsString();
        }

        final lines = content.split('\n');
        if (lines.length < 2) {
          throw Exception(
            "CSV must contain a header row and at least one product row",
          );
        }

        final header = lines[0]
            .split(',')
            .map((h) => h.trim().toLowerCase())
            .toList();
        final List<Product> list = [];

        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isEmpty) continue;

          final cells = line.split(',').map((c) => c.trim()).toList();
          if (cells.length < header.length) continue;

          final Map<String, String> rowMap = {};
          for (int j = 0; j < header.length; j++) {
            rowMap[header[j]] = cells[j];
          }

          final name = rowMap['name'] ?? 'Unnamed CSV Product';
          final price = double.tryParse(rowMap['price'] ?? '0.0') ?? 0.0;
          final oldPrice =
              double.tryParse(
                rowMap['originalprice'] ?? rowMap['oldprice'] ?? '0.0',
              ) ??
              0.0;

          list.add(
            Product(
              id: 'csv_${DateTime.now().millisecondsSinceEpoch}_${name.hashCode}',
              name: name,
              brand: rowMap['brand'] ?? 'ShopVerse',
              description: rowMap['description'] ?? 'No description provided',
              price: price,
              oldPrice: oldPrice,
              imageUrl:
                  rowMap['imageurl'] ??
                  rowMap['thumbnail'] ??
                  'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=800',
              category: rowMap['category'] ?? 'Grocery',
              stock: int.tryParse(rowMap['stock'] ?? '50') ?? 50,
            ),
          );
        }

        setState(() {
          _parsedProducts = list;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Failed to parse CSV file: $e";
      });
    }
  }

  // ── Batch Import to Provider / Firestore ─────────────────────────────────
  Future<void> _commitImport() async {
    if (_parsedProducts.isEmpty) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final productProv = Provider.of<ProductProvider>(context, listen: false);

      for (var product in _parsedProducts) {
        await productProv.addProduct(product);
      }

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 10),
                Text('Success!', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            content: Text(
              'Successfully imported ${_parsedProducts.length} products to ShopVerse in real time!',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Pop Dialog
                  Navigator.pop(context); // Pop Screen
                },
                child: const Text(
                  'OK',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Import failed: $e";
      });
    } finally {
      setState(() {
        _isSaving = false;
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
      appBar: AppBar(
        title: const Text(
          'Bulk Import Products',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDark ? AppColors.darkCard : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        elevation: 0.5,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: isDark ? Colors.grey : Colors.black54,
          tabs: const [
            Tab(text: 'DummyJSON'),
            Tab(text: 'JSON File'),
            Tab(text: 'CSV File'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 1. DummyJSON Tab
                _buildDummyJSONTab(isDark),

                // 2. JSON File Tab
                _buildFileTab(
                  isDark,
                  title: 'Import JSON Catalog',
                  instructions:
                      'Upload a local product catalog matching standard array layout:\n[\n  {"name": "Apples", "price": 100, "category": "Grocery"}\n]',
                  icon: Icons.code_rounded,
                  onTap: _importLocalJSON,
                ),

                // 3. CSV File Tab
                _buildFileTab(
                  isDark,
                  title: 'Import CSV Sheet',
                  instructions:
                      'Upload a spreadsheet matching column formats:\nname, price, originalPrice, description, category, brand, stock, imageUrl',
                  icon: Icons.table_chart_outlined,
                  onTap: _importLocalCSV,
                ),
              ],
            ),
          ),

          // Preview List if products loaded
          if (_parsedProducts.isNotEmpty)
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? AppColors.darkSeparator
                          : AppColors.separator,
                      width: 0.5,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    const Text(
                      'Import Preview',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _parsedProducts.length,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, i) =>
                            _AddProductPreview(product: _parsedProducts[i]),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Error Display
          if (_errorMessage != null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                color: Colors.red[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.redAccent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Preview & Publish Controls
          if (_parsedProducts.isNotEmpty) _buildPublishFooter(isDark),
        ],
      ),
    );
  }

  Widget _buildDummyJSONTab(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        color: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.api, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text(
                    'DummyJSON Public Seed',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Fetch free and realistic e-commerce mock products (smartphones, groceries, laptops, etc.) to seed your ShopVerse store catalog instantly.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _limitController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Fetch Limit',
                  hintText: 'e.g. 30',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isFetchingDummy ? null : _fetchFromDummyJSON,
                  icon: _isFetchingDummy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.download_rounded),
                  label: const Text('FETCH AND PREVIEW'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileTab(
    bool isDark, {
    required String title,
    required String instructions,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        color: isDark ? AppColors.darkCard : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Icon(
                icon,
                size: 64,
                color: AppColors.primary.withValues(alpha: 0.8),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                instructions,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: onTap,
                  icon: const Icon(Icons.file_present),
                  label: const Text('CHOOSE LOCAL FILE'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPublishFooter(bool isDark) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkSeparator : AppColors.separator,
            width: 0.5,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.playlist_add_check,
                color: Colors.green,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Parsed ${_parsedProducts.length} items correctly',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Catalog Sync',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      'Ready to publish',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _commitImport,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'IMPORT TO FIRESTORE',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
