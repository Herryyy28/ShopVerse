import 'package:flutter/material.dart';
import 'package:shopverse/models/product.dart';
import 'package:shopverse/providers/product_provider.dart';

class DemoSeederService {
  static const List<Map<String, dynamic>> _demoProducts = [
    // ---------------- VEGGIES (c1) ----------------
    {
      'sku': 'DEMO-VEG-001',
      'name': 'Fresh Organic Tomatoes',
      'desc':
          'Locally sourced organic red tomatoes, perfect for salads and cooking.',
      'price': 40.0,
      'oldPrice': 60.0,
      'category': 'Veggies',
      'catId': 'c1',
      'image':
          'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?w=800',
    },
    {
      'sku': 'DEMO-VEG-002',
      'name': 'Premium Hass Avocados',
      'desc': 'Rich and creamy Hass avocados, high in healthy fats.',
      'price': 150.0,
      'oldPrice': 200.0,
      'category': 'Veggies',
      'catId': 'c1',
      'image':
          'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?w=800',
    },
    {
      'sku': 'DEMO-VEG-003',
      'name': 'Crisp Iceberg Lettuce',
      'desc': 'Fresh and crunchy iceberg lettuce, packed daily.',
      'price': 60.0,
      'oldPrice': 80.0,
      'category': 'Veggies',
      'catId': 'c1',
      'image':
          'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=800',
    },
    {
      'sku': 'DEMO-VEG-004',
      'name': 'Fresh Green Capsicum',
      'desc': 'Vibrant and crunchy green bell peppers.',
      'price': 45.0,
      'oldPrice': 65.0,
      'category': 'Veggies',
      'catId': 'c1',
      'image':
          'https://images.unsplash.com/photo-1563514227147-6d2ff665a6a0?w=800',
    },
    {
      'sku': 'DEMO-VEG-005',
      'name': 'Organic Baby Potatoes',
      'desc': 'Tender baby potatoes, ideal for roasting.',
      'price': 35.0,
      'oldPrice': 50.0,
      'category': 'Veggies',
      'catId': 'c1',
      'image':
          'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=800',
    },

    // ---------------- DAIRY (c2) ----------------
    {
      'sku': 'DEMO-DAIRY-001',
      'name': 'Amul Taaza Toned Milk',
      'desc': 'Pasteurized toned milk, rich in calcium and vitamins.',
      'price': 27.0,
      'oldPrice': 30.0,
      'category': 'Dairy',
      'catId': 'c2',
      'image':
          'https://images.unsplash.com/photo-1563636619-e9143da7973b?w=800',
    },
    {
      'sku': 'DEMO-DAIRY-002',
      'name': 'Amul Pasteurised Butter',
      'desc': 'Deliciously rich and creamy butter.',
      'price': 55.0,
      'oldPrice': 60.0,
      'category': 'Dairy',
      'catId': 'c2',
      'image':
          'https://images.unsplash.com/photo-1589985270826-4b7bb135bc9d?w=800',
    },
    {
      'sku': 'DEMO-DAIRY-003',
      'name': 'Amul Cheese Slices',
      'desc': 'Perfectly sliced cheese for sandwiches and burgers.',
      'price': 130.0,
      'oldPrice': 140.0,
      'category': 'Dairy',
      'catId': 'c2',
      'image':
          'https://images.unsplash.com/photo-1631379471186-068393faea4e?w=800',
    },
    {
      'sku': 'DEMO-DAIRY-004',
      'name': 'Milky Mist Paneer',
      'desc': 'Soft and fresh paneer cubes.',
      'price': 95.0,
      'oldPrice': 110.0,
      'category': 'Dairy',
      'catId': 'c2',
      'image':
          'https://images.unsplash.com/photo-1628186178783-7d8b5a037bce?w=800',
    },
    {
      'sku': 'DEMO-DAIRY-005',
      'name': 'Amul Fresh Curd',
      'desc': 'Thick, fresh and creamy Dahi.',
      'price': 40.0,
      'oldPrice': 45.0,
      'category': 'Dairy',
      'catId': 'c2',
      'image':
          'https://images.unsplash.com/photo-1571212515416-fef01ebbcfbb?w=800',
    },

    // ---------------- SNACKS (c3) ----------------
    {
      'sku': 'DEMO-SNK-001',
      'name': 'Lay\'s Classic Salted Chips',
      'desc': 'Crispy potato chips perfectly salted.',
      'price': 20.0,
      'oldPrice': 20.0,
      'category': 'Snacks',
      'catId': 'c3',
      'image':
          'https://images.unsplash.com/photo-1566478989037-eec170784d0b?w=800',
    },
    {
      'sku': 'DEMO-SNK-002',
      'name': 'Kurkure Masala Munch',
      'desc': 'Spicy, crunchy, and irresistible.',
      'price': 20.0,
      'oldPrice': 20.0,
      'category': 'Snacks',
      'catId': 'c3',
      'image':
          'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?w=800',
    },
    {
      'sku': 'DEMO-SNK-003',
      'name': 'Haldiram\'s Aloo Bhujia',
      'desc': 'Crispy potato noodles infused with spices.',
      'price': 110.0,
      'oldPrice': 120.0,
      'category': 'Snacks',
      'catId': 'c3',
      'image':
          'https://images.unsplash.com/photo-1600336153113-d66c79ec3fc0?w=800',
    },
    {
      'sku': 'DEMO-SNK-004',
      'name': 'Bingo Mad Angles',
      'desc': 'Achari Masti flavor with a perfect crunch.',
      'price': 20.0,
      'oldPrice': 20.0,
      'category': 'Snacks',
      'catId': 'c3',
      'image':
          'https://images.unsplash.com/photo-1599500057209-e85dfb90c793?w=800',
    },
    {
      'sku': 'DEMO-SNK-005',
      'name': 'Parle-G Gold Biscuits',
      'desc': 'The classic Indian glucose biscuit.',
      'price': 10.0,
      'oldPrice': 10.0,
      'category': 'Snacks',
      'catId': 'c3',
      'image':
          'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=800',
    },

    // ---------------- DRINKS (c4) ----------------
    {
      'sku': 'DEMO-DRK-001',
      'name': 'Coca-Cola 750ml',
      'desc': 'Refreshing original Coca-Cola taste.',
      'price': 40.0,
      'oldPrice': 40.0,
      'category': 'Drinks',
      'catId': 'c4',
      'image':
          'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?w=800',
    },
    {
      'sku': 'DEMO-DRK-002',
      'name': 'Sprite 750ml',
      'desc': 'Clear, crisp, lemon-lime flavor.',
      'price': 40.0,
      'oldPrice': 40.0,
      'category': 'Drinks',
      'catId': 'c4',
      'image':
          'https://images.unsplash.com/photo-1625772299848-391b6a87d7b3?w=800',
    },
    {
      'sku': 'DEMO-DRK-003',
      'name': 'Tropicana 100% Orange Juice',
      'desc': 'Pure orange juice with no added sugar.',
      'price': 120.0,
      'oldPrice': 140.0,
      'category': 'Drinks',
      'catId': 'c4',
      'image':
          'https://images.unsplash.com/photo-1613478223719-2ab802602423?w=800',
    },
    {
      'sku': 'DEMO-DRK-004',
      'name': 'Red Bull Energy Drink',
      'desc': 'Vitalizes body and mind. 250ml can.',
      'price': 125.0,
      'oldPrice': 125.0,
      'category': 'Drinks',
      'catId': 'c4',
      'image':
          'https://images.unsplash.com/photo-1622543925917-763c34d1a86e?w=800',
    },
    {
      'sku': 'DEMO-DRK-005',
      'name': 'Paper Boat Aam Panna',
      'desc': 'Traditional raw mango drink.',
      'price': 30.0,
      'oldPrice': 35.0,
      'category': 'Drinks',
      'catId': 'c4',
      'image':
          'https://images.unsplash.com/photo-1546173159-315724a31696?w=800',
    },

    // ---------------- BEAUTY (c5) ----------------
    {
      'sku': 'DEMO-BTY-001',
      'name': 'Dove Daily Shine Shampoo',
      'desc': 'For soft, smooth, and glowing hair.',
      'price': 240.0,
      'oldPrice': 280.0,
      'category': 'Beauty',
      'catId': 'c5',
      'image':
          'https://images.unsplash.com/photo-1631730486784-5456119f69ae?w=800',
    },
    {
      'sku': 'DEMO-BTY-002',
      'name': 'Nivea Soft Moisturizer',
      'desc': 'Light refreshing moisturizing cream.',
      'price': 160.0,
      'oldPrice': 199.0,
      'category': 'Beauty',
      'catId': 'c5',
      'image':
          'https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b?w=800',
    },
    {
      'sku': 'DEMO-BTY-003',
      'name': 'Lakme Face Powder',
      'desc': 'Flawless matte finish face powder.',
      'price': 150.0,
      'oldPrice': 180.0,
      'category': 'Beauty',
      'catId': 'c5',
      'image':
          'https://images.unsplash.com/photo-1590156546946-cb5afcf4e0bc?w=800',
    },
    {
      'sku': 'DEMO-BTY-004',
      'name': 'Mamaearth Vitamin C Face Wash',
      'desc': 'Glowing skin face wash with Vitamin C & Turmeric.',
      'price': 259.0,
      'oldPrice': 299.0,
      'category': 'Beauty',
      'catId': 'c5',
      'image':
          'https://images.unsplash.com/photo-1556228578-0d85b1a4d571?w=800',
    },
    {
      'sku': 'DEMO-BTY-005',
      'name': 'Maybelline SuperStay Matte Ink',
      'desc': 'Long-lasting matte liquid lipstick.',
      'price': 550.0,
      'oldPrice': 699.0,
      'category': 'Beauty',
      'catId': 'c5',
      'image':
          'https://images.unsplash.com/photo-1586495777744-4413f21062fa?w=800',
    },

    // ---------------- HOME (c6) ----------------
    {
      'sku': 'DEMO-HOM-001',
      'name': 'Milton Thermosteel Water Bottle',
      'desc': '24 hours hot and cold insulated bottle.',
      'price': 850.0,
      'oldPrice': 1150.0,
      'category': 'Home',
      'catId': 'c6',
      'image':
          'https://images.unsplash.com/photo-1602143407151-7111542de6e8?w=800',
    },
    {
      'sku': 'DEMO-HOM-002',
      'name': 'Prestige Non-Stick Fry Pan',
      'desc': 'Durable non-stick cookware with glass lid.',
      'price': 999.0,
      'oldPrice': 1450.0,
      'category': 'Home',
      'catId': 'c6',
      'image':
          'https://images.unsplash.com/photo-1584990347449-a6fe7c6c4c68?w=800',
    },
    {
      'sku': 'DEMO-HOM-003',
      'name': 'Philips 9W LED Bulb',
      'desc': 'Energy-efficient bright white LED bulb.',
      'price': 120.0,
      'oldPrice': 160.0,
      'category': 'Home',
      'catId': 'c6',
      'image':
          'https://images.unsplash.com/photo-1513506003901-1e6a229e9d15?w=800',
    },
    {
      'sku': 'DEMO-HOM-004',
      'name': 'Scotch-Brite Cleaning Sponge (Pack of 3)',
      'desc': 'Heavy-duty scrub sponge for tough stains.',
      'price': 90.0,
      'oldPrice': 120.0,
      'category': 'Home',
      'catId': 'c6',
      'image':
          'https://images.unsplash.com/photo-1585255318083-d53664d42234?w=800',
    },
    {
      'sku': 'DEMO-HOM-005',
      'name': 'Tupperware Storage Container Set',
      'desc': 'Airtight food storage containers.',
      'price': 750.0,
      'oldPrice': 999.0,
      'category': 'Home',
      'catId': 'c6',
      'image':
          'https://images.unsplash.com/photo-1620608753238-66275f6d76bb?w=800',
    },

    // ---------------- PHARMA (c7) ----------------
    {
      'sku': 'DEMO-PHA-001',
      'name': 'Omron Digital Thermometer',
      'desc': 'Accurate and fast digital body thermometer.',
      'price': 220.0,
      'oldPrice': 250.0,
      'category': 'Pharma',
      'catId': 'c7',
      'image':
          'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800',
    },
    {
      'sku': 'DEMO-PHA-002',
      'name': 'Comprehensive First Aid Kit',
      'desc': 'Essential first aid kit for home and travel.',
      'price': 450.0,
      'oldPrice': 600.0,
      'category': 'Pharma',
      'catId': 'c7',
      'image':
          'https://images.unsplash.com/photo-1603398938378-e54eab446dde?w=800',
    },
    {
      'sku': 'DEMO-PHA-003',
      'name': 'Absorbent Cotton Roll (100g)',
      'desc': '100% pure sterilized cotton.',
      'price': 50.0,
      'oldPrice': 65.0,
      'category': 'Pharma',
      'catId': 'c7',
      'image':
          'https://images.unsplash.com/photo-1584017911766-d451b3d0e843?w=800',
    },
    {
      'sku': 'DEMO-PHA-004',
      'name': 'Dettol Instant Hand Sanitizer',
      'desc': 'Kills 99.9% of germs without water.',
      'price': 120.0,
      'oldPrice': 150.0,
      'category': 'Pharma',
      'catId': 'c7',
      'image':
          'https://images.unsplash.com/photo-1584744982491-665216d95f8b?w=800',
    },
    {
      'sku': 'DEMO-PHA-005',
      'name': 'Hansaplast Washproof Bandages (Box of 20)',
      'desc': 'Waterproof adhesive bandages for minor cuts.',
      'price': 45.0,
      'oldPrice': 60.0,
      'category': 'Pharma',
      'catId': 'c7',
      'image':
          'https://images.unsplash.com/photo-1618423853112-a72eb33c5e00?w=800',
    },

    // ---------------- BAKERY (c8) ----------------
    {
      'sku': 'DEMO-BAK-001',
      'name': 'Britannia 100% Whole Wheat Bread',
      'desc': 'Freshly baked whole wheat bread.',
      'price': 45.0,
      'oldPrice': 50.0,
      'category': 'Bakery',
      'catId': 'c8',
      'image':
          'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=800',
    },
    {
      'sku': 'DEMO-BAK-002',
      'name': 'Rich Chocolate Truffle Cake (500g)',
      'desc': 'Decadent and rich dark chocolate cake.',
      'price': 550.0,
      'oldPrice': 650.0,
      'category': 'Bakery',
      'catId': 'c8',
      'image':
          'https://images.unsplash.com/photo-1578985545062-69928b1ea383?w=800',
    },
    {
      'sku': 'DEMO-BAK-003',
      'name': 'French Butter Croissant',
      'desc': 'Flaky, buttery, and freshly baked croissant.',
      'price': 80.0,
      'oldPrice': 100.0,
      'category': 'Bakery',
      'catId': 'c8',
      'image':
          'https://images.unsplash.com/photo-1555507036-ab1f4038808a?w=800',
    },
    {
      'sku': 'DEMO-BAK-004',
      'name': 'Fresh Blueberry Muffin',
      'desc': 'Soft muffin loaded with real blueberries.',
      'price': 90.0,
      'oldPrice': 120.0,
      'category': 'Bakery',
      'catId': 'c8',
      'image':
          'https://images.unsplash.com/photo-1607958996333-41aef7caefaa?w=800',
    },
    {
      'sku': 'DEMO-BAK-005',
      'name': 'Fudge Chocolate Brownie',
      'desc': 'Gooey and dense chocolate brownie square.',
      'price': 70.0,
      'oldPrice': 90.0,
      'category': 'Bakery',
      'catId': 'c8',
      'image':
          'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=800',
    },
  ];

  static Future<void> seedProducts(
    BuildContext context,
    ProductProvider provider,
    String sellerUid,
  ) async {
    int addedCount = 0;
    int skippedCount = 0;

    for (var demoData in _demoProducts) {
      final sku = demoData['sku'];
      // Check if product with this SKU already exists
      final exists = provider.products.any((p) => p.inventory.sku == sku);

      if (exists) {
        skippedCount++;
        continue;
      }

      final product = Product(
        id: 'DEMO-${DateTime.now().millisecondsSinceEpoch}-$sku',
        name: demoData['name'],
        description: demoData['desc'],
        brand: 'ShopVerse Demo',
        category: demoData['category'],
        categoryId: demoData['catId'],
        price: demoData['price'],
        oldPrice: demoData['oldPrice'],
        imageUrl: demoData['image'],
        vendorId: sellerUid,
        vendorName: 'Demo Partner Store',
        unit: '1 Unit',
        rating: 4.8,
        reviews: 120,
        isVeg: true,
        inventory: Inventory(
          stock: 50,
          status: 'in_stock',
          sku: sku,
          lowStockThreshold: 5,
        ),
        seller: SellerInfo(id: sellerUid, name: 'Demo Partner Store'),
        pricing: Pricing(
          currentPrice: demoData['price'],
          originalPrice: demoData['oldPrice'],
          discountPercentage:
              ((demoData['oldPrice'] - demoData['price']) /
                  demoData['oldPrice']) *
              100,
        ),
      );

      await provider.addProduct(product);
      addedCount++;
    }

    if (context.mounted) {
      if (addedCount == 0 && skippedCount > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Demo catalog already exists. No duplicates created.',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully seeded $addedCount demo products!'),
          ),
        );
      }
    }
  }
}
