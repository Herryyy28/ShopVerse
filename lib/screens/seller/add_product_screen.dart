import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/models/product.dart';
import 'package:shopverse/providers/product_provider.dart';
import 'package:shopverse/providers/category_provider.dart';
import 'package:shopverse/services/firebase_service.dart';
import 'package:shopverse/providers/auth_provider.dart';
import 'package:shopverse/core/theme/app_colors.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product;

  const AddProductScreen({
    super.key,
    this.product,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for general information
  late TextEditingController _nameController;
  late TextEditingController _brandController;
  late TextEditingController _descController;
  late TextEditingController _unitController;
  late TextEditingController _subcategoryController;

  // Controllers for pricing & inventory
  late TextEditingController _priceController;
  late TextEditingController _oldPriceController;
  late TextEditingController _skuController;
  late TextEditingController _stockController;
  late TextEditingController _lowStockThresholdController;

  // Controllers for policies & digital media
  late TextEditingController _deliveryInfoController;
  late TextEditingController _returnPolicyController;
  late TextEditingController _warrantyController;
  late TextEditingController _videoUrlController;
  late TextEditingController _arModelUrlController;
  late TextEditingController _view360UrlController;
  late TextEditingController _tagsController;

  String _selectedCategory = 'Grocery';
  bool _isVeg = true;
  bool _isFeatured = false;
  bool _isBestSeller = false;
  bool _isNew = true;

  PlatformFile? _imageFile;
  bool _isUploading = false;
  String? _existingImageUrl;

  // Additional Media state
  List<String> _additionalImages = [];
  final TextEditingController _additionalImageController =
      TextEditingController();

  // Dynamic Specs state
  List<MapEntry<String, String>> _specifications = [];
  final TextEditingController _specKeyController = TextEditingController();
  final TextEditingController _specValueController = TextEditingController();

  // Dynamic Variants state
  List<ProductVariant> _variants = [];
  final TextEditingController _variantNameController = TextEditingController();
  final TextEditingController _variantOptionsController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _brandController = TextEditingController(text: p?.brand ?? '');
    _descController = TextEditingController(text: p?.description ?? '');
    _priceController = TextEditingController(text: p?.price.toString() ?? '');
    _oldPriceController = TextEditingController(
      text: p?.oldPrice.toString() ?? '',
    );
    _unitController = TextEditingController(text: p?.unit ?? 'unit');
    _subcategoryController = TextEditingController(text: p?.subcategory ?? '');
    _skuController = TextEditingController(text: p?.sku ?? '');
    _stockController = TextEditingController(text: p?.stock.toString() ?? '50');
    _lowStockThresholdController = TextEditingController(
      text: p?.lowStockThreshold.toString() ?? '5',
    );
    _deliveryInfoController = TextEditingController(
      text: p?.deliveryInfo ?? 'Standard Delivery (2-4 days)',
    );
    _returnPolicyController = TextEditingController(
      text: p?.returnPolicy.displayText ?? '7 Days Return Policy',
    );
    _warrantyController = TextEditingController(
      text: p?.warranty.displayText ?? 'No Warranty',
    );
    _videoUrlController = TextEditingController(text: p?.videoUrl ?? '');
    _arModelUrlController = TextEditingController(text: p?.arModelUrl ?? '');
    _view360UrlController = TextEditingController(text: p?.view360Url ?? '');
    _tagsController = TextEditingController(text: (p?.tags ?? []).join(', '));

    _selectedCategory = p?.category ?? 'Grocery';
    _isVeg = p?.isVeg ?? true;
    _isFeatured = p?.isFeatured ?? false;
    _isBestSeller = p?.isBestSeller ?? false;
    _isNew = p?.isNew ?? true;
    _existingImageUrl = p?.imageUrl;

    if (p != null) {
      _additionalImages = List<String>.from(p.images);
      _specifications = p.specifications.entries
          .map((e) => MapEntry(e.key, e.value.toString()))
          .toList();
      _variants = List<ProductVariant>.from(p.variants);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _oldPriceController.dispose();
    _unitController.dispose();
    _subcategoryController.dispose();
    _skuController.dispose();
    _stockController.dispose();
    _lowStockThresholdController.dispose();
    _deliveryInfoController.dispose();
    _returnPolicyController.dispose();
    _warrantyController.dispose();
    _videoUrlController.dispose();
    _arModelUrlController.dispose();
    _view360UrlController.dispose();
    _tagsController.dispose();
    _additionalImageController.dispose();
    _specKeyController.dispose();
    _specValueController.dispose();
    _variantNameController.dispose();
    _variantOptionsController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    setState(() => _imageFile = result.first);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    final authProv = Provider.of<AuthProvider>(context, listen: false);
    final productProv = Provider.of<ProductProvider>(context, listen: false);
    
    if (_imageFile == null && _existingImageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload a main product image'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      String imageUrl = _existingImageUrl ?? '';
      if (_imageFile != null) {
        imageUrl = await FirebaseService.uploadImage(_imageFile);
      }

      final Map<String, String> specMap = {};
      for (var entry in _specifications) {
        specMap[entry.key] = entry.value;
      }

      final tagsList = _tagsController.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      final newProduct = Product(
        id:
            widget.product?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        brand: _brandController.text.trim().isEmpty
            ? 'ShopVerse'
            : _brandController.text.trim(),
        description: _descController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        oldPrice: double.tryParse(_oldPriceController.text.trim()) ?? 0.0,
        imageUrl: imageUrl,
        images: _additionalImages,
        category: _selectedCategory,
        rating: widget.product?.rating ?? 4.5,
        reviews: widget.product?.reviews ?? 100,
        isVeg: _isVeg,
        unit: _unitController.text.trim(),
        variants: _variants,
        specifications: specMap,
        videoUrl: _videoUrlController.text.trim().isEmpty
            ? null
            : _videoUrlController.text.trim(),
        arModelUrl: _arModelUrlController.text.trim().isEmpty
            ? null
            : _arModelUrlController.text.trim(),
        view360Url: _view360UrlController.text.trim().isEmpty
            ? null
            : _view360UrlController.text.trim(),
        vendorId: widget.product?.vendorId ?? 
            authProv.user?.uid ?? 
            'shopverse_seller',
        vendorName: widget.product?.vendorName ?? 
            authProv.user?.name ?? 
            'Partner Store',
        stock: int.tryParse(_stockController.text.trim()) ?? 50,
        sku: _skuController.text.trim(),
        lowStockThreshold:
            int.tryParse(_lowStockThresholdController.text.trim()) ?? 5,
        subcategory: _subcategoryController.text.trim(),
        isFeatured: _isFeatured,
        isBestSeller: _isBestSeller,
        isNew: _isNew,
        tags: tagsList,
        deliveryInfo: _deliveryInfoController.text.trim(),
        returnPolicy: _returnPolicyController.text.trim(),
        warranty: _warrantyController.text.trim(),
      );

      if (widget.product == null) {
        await productProv.addProduct(newProduct);
      } else {
        await productProv.updateProduct(newProduct);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.product == null
                  ? 'Product added successfully!'
                  : 'Product updated successfully!',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving product: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  void _addAdditionalImageUrl() {
    final url = _additionalImageController.text.trim();
    if (url.isNotEmpty) {
      setState(() {
        _additionalImages.add(url);
        _additionalImageController.clear();
      });
    }
  }

  void _addSpecification() {
    final key = _specKeyController.text.trim();
    final val = _specValueController.text.trim();
    if (key.isNotEmpty && val.isNotEmpty) {
      setState(() {
        _specifications.add(MapEntry(key, val));
        _specKeyController.clear();
        _specValueController.clear();
      });
    }
  }

  void _addVariant() {
    final name = _variantNameController.text.trim();
    final rawOptions = _variantOptionsController.text.trim();
    if (name.isNotEmpty && rawOptions.isNotEmpty) {
      final opts = rawOptions
          .split(',')
          .map((o) => o.trim())
          .where((o) => o.isNotEmpty)
          .toList();
      if (opts.isNotEmpty) {
        setState(() {
          _variants.add(
            ProductVariant(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: name,
              options: opts,
            ),
          );
          _variantNameController.clear();
          _variantOptionsController.clear();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryProv = Provider.of<CategoryProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<List<CategoryItem>>(
      stream: categoryProv.categoriesStream,
      builder: (context, snapshot) {
        final categories = snapshot.data ?? categoryProv.categories;

        return DefaultTabController(
          length: 4,
          child: Scaffold(
            backgroundColor: isDark
                ? AppColors.darkBackground
                : AppColors.backgroundColor,
            appBar: AppBar(
              title: Text(
                widget.product == null ? 'Add Product' : 'Edit Product',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              backgroundColor: isDark ? AppColors.darkCard : Colors.white,
              foregroundColor: isDark ? Colors.white : Colors.black,
              elevation: 0.5,
              bottom: const TabBar(
                isScrollable: true,
                tabs: [
                  Tab(icon: Icon(Icons.info_outline), text: 'Info & Media'),
                  Tab(
                    icon: Icon(Icons.monetization_on_outlined),
                    text: 'Price & Stock',
                  ),
                  Tab(
                    icon: Icon(Icons.list_alt_outlined),
                    text: 'Specs & Variants',
                  ),
                  Tab(
                    icon: Icon(Icons.policy_outlined),
                    text: 'Flags & Policies',
                  ),
                ],
              ),
            ),
            body: Form(
              key: _formKey,
              child: TabBarView(
                children: [
                  // 1. Info & Media Tab
                  _buildTabContent([
                    _buildSectionHeader('Basic Information'),
                    _buildCard([
                      _buildTextField(
                        _nameController,
                        'Product Name*',
                        'Enter product name',
                        validator: (v) => v!.isEmpty ? 'Enter name' : null,
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        _brandController,
                        'Brand Name',
                        'e.g. ShopVerse, Nike',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        _descController,
                        'Description*',
                        'Enter product details',
                        maxLines: 3,
                        validator: (v) =>
                            v!.isEmpty ? 'Enter description' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue:
                                  categories.any(
                                    (c) => c.name == _selectedCategory,
                                  )
                                  ? _selectedCategory
                                  : (categories.isNotEmpty
                                        ? categories.first.name
                                        : null),
                              items: categories
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c.name,
                                      child: Text(c.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedCategory = v!),
                              decoration: const InputDecoration(
                                labelText: 'Category*',
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              _subcategoryController,
                              'Subcategory',
                              'e.g. Sneakers, Soft Drinks',
                            ),
                          ),
                        ],
                      ),
                    ]),

                    _buildSectionHeader('Product Images & Media'),
                    _buildCard([
                      const Text(
                        'Main Image*',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          height: 140,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurface2
                                : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.borderDark
                                  : Colors.grey[300]!,
                            ),
                          ),
                          child: _imageFile != null
                              ? const Center(
                                  child: Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 48,
                                  ),
                                )
                              : _existingImageUrl != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    _existingImageUrl!,
                                    fit: BoxFit.contain,
                                  ),
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 36,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'Select Main Image File',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Additional Images (URLs)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              _additionalImageController,
                              'Image URL',
                              'Enter image link...',
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _addAdditionalImageUrl,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('ADD'),
                          ),
                        ],
                      ),
                      if (_additionalImages.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _additionalImages.map((url) {
                            return Chip(
                              label: Text(
                                url.length > 20
                                    ? '${url.substring(0, 17)}...'
                                    : url,
                                style: const TextStyle(fontSize: 11),
                              ),
                              deleteIcon: const Icon(Icons.close, size: 14),
                              onDeleted: () {
                                setState(() {
                                  _additionalImages.remove(url);
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _buildTextField(
                        _videoUrlController,
                        'Product Video URL',
                        'Enter video link (optional)',
                      ),
                    ]),
                  ]),

                  // 2. Pricing & Stock Tab
                  _buildTabContent([
                    _buildSectionHeader('Pricing (INR)'),
                    _buildCard([
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              _priceController,
                              'Selling Price*',
                              '₹ price',
                              keyboardType: TextInputType.number,
                              validator: (v) => v!.isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              _oldPriceController,
                              'Original Price (MRP)',
                              '₹ original',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    ]),

                    _buildSectionHeader('Inventory & Logistics'),
                    _buildCard([
                      _buildTextField(
                        _skuController,
                        'SKU Code',
                        'e.g. APX-NV-G7',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              _stockController,
                              'Stock Available*',
                              'e.g. 50',
                              keyboardType: TextInputType.number,
                              validator: (v) => v!.isEmpty ? 'Required' : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              _lowStockThresholdController,
                              'Low Stock Alert*',
                              'e.g. 5',
                              keyboardType: TextInputType.number,
                              validator: (v) => v!.isEmpty ? 'Required' : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        _unitController,
                        'Measurement Unit*',
                        'e.g. 1 unit, 500 ml, 1 kg',
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                    ]),
                  ]),

                  // 3. Specs & Variants Tab
                  _buildTabContent([
                    _buildSectionHeader('Dynamic Specifications'),
                    _buildCard([
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              _specKeyController,
                              'Spec Title',
                              'e.g. Material',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              _specValueController,
                              'Spec Value',
                              'e.g. Synthetic Knit',
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(
                              Icons.add_circle,
                              color: AppColors.primary,
                            ),
                            onPressed: _addSpecification,
                          ),
                        ],
                      ),
                      if (_specifications.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _specifications.length,
                          itemBuilder: (context, i) {
                            final spec = _specifications[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.darkSurface2
                                            : Colors.grey[100],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${spec.key}: ${spec.value}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppColors.brandRed,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _specifications.removeAt(i);
                                      });
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ]),

                    _buildSectionHeader('Product Variants (Options)'),
                    _buildCard([
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              _variantNameController,
                              'Variant (e.g. Size)',
                              'e.g. Size, Color',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildTextField(
                              _variantOptionsController,
                              'Options',
                              'comma-separated, e.g. S,M,L',
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(
                              Icons.add_circle,
                              color: AppColors.primary,
                            ),
                            onPressed: _addVariant,
                          ),
                        ],
                      ),
                      if (_variants.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _variants.length,
                          itemBuilder: (context, i) {
                            final variant = _variants[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.darkSurface2
                                            : Colors.grey[100],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${variant.name}: ${variant.options.join(", ")}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: AppColors.brandRed,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _variants.removeAt(i);
                                      });
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ]),

                    _buildSectionHeader('Digital Overlays'),
                    _buildCard([
                      _buildTextField(
                        _arModelUrlController,
                        'AR Model Link (.glb)',
                        'Enter 3D model glb link',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        _view360UrlController,
                        '360° View Indicator',
                        'e.g. true',
                      ),
                    ]),
                  ]),

                  // 4. Flags & Policies Tab
                  _buildTabContent([
                    _buildSectionHeader('E-commerce Visibility & Badges'),
                    _buildCard([
                      SwitchListTile(
                        title: const Text('Vegetarian / Organic?'),
                        subtitle: const Text(
                          'Enable for green label classification',
                        ),
                        value: _isVeg,
                        activeThumbColor: Colors.green,
                        onChanged: (v) => setState(() => _isVeg = v),
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Featured Product'),
                        subtitle: const Text('Highlight on home banners'),
                        value: _isFeatured,
                        activeThumbColor: AppColors.primary,
                        onChanged: (v) => setState(() => _isFeatured = v),
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Best Seller Badge'),
                        subtitle: const Text('Tag item as high demand'),
                        value: _isBestSeller,
                        activeThumbColor: Colors.orange,
                        onChanged: (v) => setState(() => _isBestSeller = v),
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('New Arrival Flag'),
                        subtitle: const Text('Promote as fresh catalog entry'),
                        value: _isNew,
                        activeThumbColor: Colors.purple,
                        onChanged: (v) => setState(() => _isNew = v),
                      ),
                      const SizedBox(height: 8),
                      _buildTextField(
                        _tagsController,
                        'Search Tags',
                        'comma separated e.g. green, shoes, organic',
                      ),
                    ]),

                    _buildSectionHeader('Logistical Policies'),
                    _buildCard([
                      _buildTextField(
                        _deliveryInfoController,
                        'Delivery Information',
                        'e.g. Free delivery in 2 days',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        _returnPolicyController,
                        'Return Policy',
                        'e.g. 7 days return policy',
                      ),
                      const SizedBox(height: 12),
                      _buildTextField(
                        _warrantyController,
                        'Warranty details',
                        'e.g. 1 year manufacturer warranty',
                      ),
                    ]),

                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isUploading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                        ),
                        child: _isUploading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                widget.product == null
                                    ? 'PUBLISH PRODUCT'
                                    : 'UPDATE PRODUCT',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ]),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabContent(List<Widget> children) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 16, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 14,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      color: isDark ? AppColors.darkCard : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: children,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
      validator: validator,
    );
  }
}
