import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopverse/providers/category_provider.dart';
import 'package:shopverse/providers/product_provider.dart';
import 'package:shopverse/screens/shop/search_screen.dart';
import 'package:shopverse/core/theme/app_colors.dart';
import 'package:shopverse/widgets/premium_product_card.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  String? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final categoryProv = Provider.of<CategoryProvider>(context);
    final productProv = Provider.of<ProductProvider>(context);
    
    return StreamBuilder<List<CategoryItem>>(
      stream: categoryProv.categoriesStream,
      builder: (context, snapshot) {
        final categories = snapshot.data ?? categoryProv.categories;
        if (categories.isNotEmpty && _selectedCategoryId == null) {
          // Defer state update to avoid build phase errors
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _selectedCategoryId = categories.first.id;
              });
            }
          });
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('All Categories', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
            backgroundColor: AppColors.primary,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.search, color: Colors.grey, size: 20),
                        SizedBox(width: 8),
                        Text('Search categories & products...', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: categories.isEmpty 
          ? const Center(child: CircularProgressIndicator())
          : Row(
            children: [
              // LEFT: Vertical Category Menu
              Container(
                width: 90,
                color: Colors.white,
                child: ListView.builder(
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = category.id == _selectedCategoryId;
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategoryId = category.id;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.transparent,
                          border: Border(
                            left: BorderSide(
                              color: isSelected ? AppColors.primary : Colors.transparent,
                              width: 4,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : Colors.grey.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                category.icon,
                                color: isSelected ? AppColors.primary : Colors.grey.shade600,
                                size: 24,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              category.name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: isSelected ? AppColors.primary : Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              // RIGHT: Products
              Expanded(
                child: Container(
                  color: AppColors.background,
                  child: Builder(builder: (context) {
                    if (_selectedCategoryId == null) return const SizedBox();
                    
                    final selectedCat = categories.firstWhere(
                      (c) => c.id == _selectedCategoryId, 
                      orElse: () => categories.first
                    );
                    
                    // Filter products by category (case-insensitive substring match)
                    final categoryProducts = productProv.products.where(
                      (p) => p.category.toLowerCase().contains(selectedCat.name.toLowerCase()) || 
                             selectedCat.name.toLowerCase().contains(p.category.toLowerCase())
                    ).toList();

                    if (categoryProducts.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.shopping_cart_outlined, size: 48, color: Colors.blueGrey),
                            ),
                            const SizedBox(height: 16),
                            const Text('No subcategories found', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 8),
                            Text('for ${selectedCat.name}', style: const TextStyle(color: Colors.grey)),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.55,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: categoryProducts.length,
                      itemBuilder: (context, index) {
                        return PremiumProductCard(product: categoryProducts[index]);
                      },
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
