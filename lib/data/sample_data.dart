import 'package:material_ui/material_ui.dart';

import '../models/product.dart';

/// Sample in-memory catalog data for Califnco (no Firebase or backend yet).
class SampleData {
  static const List<ProductCategory> categories = [
    ProductCategory(
      id: 'all',
      name: 'All',
      icon: Icons.grid_view_rounded,
    ),
    ProductCategory(
      id: 'ro',
      name: 'RO',
      icon: Icons.water_drop_rounded,
    ),
    ProductCategory(
      id: 'uv',
      name: 'UV',
      icon: Icons.wb_sunny_outlined,
    ),
    ProductCategory(
      id: 'uf',
      name: 'UF',
      icon: Icons.grain_rounded,
    ),
    ProductCategory(
      id: 'ro_uv',
      name: 'RO + UV',
      icon: Icons.waves_rounded,
    ),
    ProductCategory(
      id: 'copper',
      name: 'Copper',
      icon: Icons.auto_awesome_rounded,
    ),
    ProductCategory(
      id: 'alkaline',
      name: 'Alkaline',
      icon: Icons.science_rounded,
    ),
    ProductCategory(
      id: 'countertop',
      name: 'Countertop',
      icon: Icons.countertops_rounded,
    ),
    ProductCategory(
      id: 'undersink',
      name: 'Under-Sink',
      icon: Icons.kitchen_rounded,
    ),
    ProductCategory(
      id: 'filters',
      name: 'Filters',
      icon: Icons.filter_alt_rounded,
    ),
  ];

  static const List<Product> products = [
    Product(
      id: 'cal-aquapro',
      name: 'Califnco AquaPro RO+UV',
      subtitle: 'Wall-Mount • Smart LED',
      categoryId: 'ro_uv',
      price: 299,
      originalPrice: 379,
      rating: 4.8,
      reviewCount: 342,
      imagePath: 'assets/images/purifier_aquapro.jpg',
      capacity: '8 Liters',
      purificationStages: '7-Stage RO + UV + UF',
      warranty: '2 Years',
      badge: 'Best Seller',
      tags: ['ro', 'uv', 'uf', 'ro_uv'],
      keywords: [
        'wall mount',
        'smart led',
        'home purifier',
        'tds',
        'hard water',
        'borewell',
        'aquapro',
      ],
      features: [
        '7-stage RO + UV + UF purification removes up to 99.9% of impurities',
        'Smart LED status strip alerts you before filters need replacement',
        'Mineral retention technology keeps drinking water crisp and balanced',
        'Food-grade 8L internal storage tank ideal for families of 4–6',
        'Free doorstep installation by a certified Califnco technician',
      ],
      specifications: {
        'Mounting': 'Wall-Mount',
        'Ideal For': 'Borewell, Tanker & Municipal Water',
        'Flow Rate': '15 Liters / hour',
        'Power Rating': '45 W',
        'Tank Material': 'Food-Grade ABS',
      },
      description:
          'Engineered for modern homes, AquaPro combines RO, UV, and UF '
          'filtration to remove dissolved impurities, bacteria, and viruses '
          'while retaining essential minerals for crisp, great-tasting '
          'drinking water every day.',
    ),
    Product(
      id: 'cal-copper',
      name: 'Califnco HydroPure Copper',
      subtitle: 'RO + UV + Active Copper',
      categoryId: 'copper',
      price: 349,
      originalPrice: 429,
      rating: 4.9,
      reviewCount: 218,
      imagePath: 'assets/images/purifier_hydropure_copper.jpg',
      capacity: '9 Liters',
      purificationStages: '8-Stage RO + UV + Copper',
      warranty: '2 Years',
      badge: 'Top Rated',
      tags: ['ro', 'uv', 'ro_uv', 'copper'],
      keywords: [
        'copper',
        'active copper',
        'hydropure',
        'wall mount',
        'immunity',
        'mineral',
        'family',
      ],
      features: [
        'Active copper infusion cartridge adds trace copper ions naturally',
        '8-stage RO + UV protection against heavy metals and microbes',
        'Refined matte-white body with brushed rose-copper trim ring',
        'Automatic shut-off when the 9L tank is full to conserve power',
        'Easy-clean drip tray and splash-free brushed metallic spout',
      ],
      specifications: {
        'Mounting': 'Wall-Mount',
        'Ideal For': 'All Water Sources (up to 2000 TDS)',
        'Flow Rate': '15 Liters / hour',
        'Power Rating': '50 W',
        'Finish': 'Matte White & Brushed Copper',
      },
      description:
          'Combines advanced 8-stage RO+UV purification with natural copper '
          'infusion in a refined matte-white and brushed-copper finish built '
          'to complement contemporary kitchens.',
    ),
    Product(
      id: 'cal-countertop',
      name: 'Califnco CounterTop Mini',
      subtitle: 'Plug & Play • Compact',
      categoryId: 'countertop',
      price: 199,
      originalPrice: 249,
      rating: 4.6,
      reviewCount: 164,
      imagePath: 'assets/images/purifier_countertop.jpg',
      capacity: '5 Liters',
      purificationStages: '5-Stage RO + Carbon',
      warranty: '1 Year',
      badge: 'New',
      tags: ['ro', 'countertop'],
      keywords: [
        'compact',
        'apartment',
        'rental',
        'portable',
        'tabletop',
        'no drilling',
        'mini',
      ],
      features: [
        'Zero drilling required — simply place on your counter and plug in',
        'Soft sky-blue translucent glass tank lets you see water levels easily',
        'Intuitive capacitive touch controls on the top panel',
        'Space-saving footprint perfect for apartments, studios, and offices',
        'Quick-release carbon & RO cartridges for effortless swaps',
      ],
      specifications: {
        'Mounting': 'Countertop (Plug & Play)',
        'Ideal For': 'Apartments, Rentals & Small Kitchens',
        'Flow Rate': '10 Liters / hour',
        'Power Rating': '36 W',
        'Tank Material': 'Tinted Borosilicate Glass',
      },
      description:
          'Ideal for apartments and compact kitchens. Zero drilling required — '
          'just plug it in and enjoy pure, fresh drinking water at a touch '
          'with modern tabletop convenience.',
    ),
    Product(
      id: 'cal-undersink',
      name: 'Califnco UnderSink Elite',
      subtitle: 'Hidden Cabinet Unit + Faucet',
      categoryId: 'undersink',
      price: 389,
      originalPrice: 459,
      rating: 4.7,
      reviewCount: 129,
      imagePath: 'assets/images/purifier_undersink.jpg',
      capacity: 'Direct Flow (12 L/hr)',
      purificationStages: '6-Stage RO + Mineralizer',
      warranty: '3 Years',
      badge: '15% OFF',
      tags: ['ro', 'undersink'],
      keywords: [
        'under sink',
        'hidden',
        'cabinet',
        'faucet',
        'direct flow',
        'modular kitchen',
        'steel',
      ],
      features: [
        'Tucks neatly inside your under-sink cabinet to save counter space',
        'Includes an arched brushed-steel dedicated drinking water faucet',
        'Direct-flow 12 L/hr filtration with no bulky external storage tank',
        'Built-in mineralizer restores healthy calcium and magnesium taste',
        'Whisper-quiet pump backed by a 3-year Califnco warranty',
      ],
      specifications: {
        'Mounting': 'Under-Sink Cabinet',
        'Ideal For': 'Modular Kitchens & Clean Countertops',
        'Flow Rate': '12 Liters / hour (Direct Flow)',
        'Power Rating': '48 W',
        'Included Faucet': 'Brushed Stainless Steel',
      },
      description:
          'Save valuable counter space with our whisper-quiet under-sink '
          'filtration system, paired with an arched brushed-steel drinking '
          'faucet that installs cleanly beside your main sink tap.',
    ),
    Product(
      id: 'cal-alkaline',
      name: 'Califnco Alkaline Max',
      subtitle: 'Balanced pH 8.5+ Hydration',
      categoryId: 'alkaline',
      price: 419,
      originalPrice: 499,
      rating: 4.9,
      reviewCount: 95,
      imagePath: 'assets/images/purifier_alkaline.jpg',
      capacity: '10 Liters',
      purificationStages: '9-Stage RO + UV + Alkaline',
      warranty: '3 Years',
      badge: 'Premium',
      tags: ['ro', 'uv', 'ro_uv', 'alkaline'],
      keywords: [
        'alkaline',
        'ph',
        'hydration',
        'premium',
        'large family',
        'glowing ring',
        'mineral',
      ],
      features: [
        '9-stage RO + UV + Alkaline system raises water pH naturally to 8.5+',
        'Glowing cyan purification ring shows live filter & UV health',
        'Generous 10L tank handles busy households and guests effortlessly',
        'Deep ocean-blue tempered glass panel resists smudges and scratches',
        'Backed by a 3-year comprehensive Califnco warranty',
      ],
      specifications: {
        'Mounting': 'Wall-Mount / Slim Countertop',
        'Ideal For': 'Large Families & Wellness-Focused Homes',
        'Flow Rate': '18 Liters / hour',
        'Power Rating': '60 W',
        'pH Output': '8.5 – 9.2 pH',
      },
      description:
          'Boosts water pH naturally with mineral-rich alkaline cartridges '
          'while delivering powerful 9-stage RO+UV purification and real-time '
          'filter monitoring via its signature glowing cyan ring.',
    ),
    Product(
      id: 'cal-filters',
      name: 'Califnco Annual Filter Kit',
      subtitle: '3-Pack Replacement Cartridges',
      categoryId: 'filters',
      price: 59,
      originalPrice: 79,
      rating: 4.7,
      reviewCount: 410,
      imagePath: 'assets/images/filter_kit.jpg',
      capacity: 'Up to 6,000 Liters',
      purificationStages: 'Sediment + Pre-Carbon + Post-Carbon',
      warranty: '6 Months',
      tags: ['filters'],
      keywords: [
        'filter',
        'replacement',
        'cartridge',
        'sediment',
        'carbon',
        'maintenance',
        'spare',
        'annual kit',
      ],
      features: [
        'Genuine Califnco 3-pack: Sediment, Pre-Carbon, and Post-Carbon',
        'Twist-and-lock seals make DIY cartridge replacement quick and clean',
        'Removes rust, sand, chlorine, odors, and fine suspended particles',
        'Rated for up to 6,000 liters or 12 months of typical household use',
        'Compatible with AquaPro, HydroPure, and Alkaline Max purifiers',
      ],
      specifications: {
        'Pack Contents': '3 Replacement Cartridges',
        'Compatibility': 'AquaPro, HydroPure, Alkaline Max',
        'Filter Life': '6,000 Liters / ~12 Months',
        'Seal Type': 'Dual O-Ring Leak-Proof Fit',
        'Installation': 'Twist-and-Lock (DIY Friendly)',
      },
      description:
          'Keep your Califnco purifier performing like new with genuine '
          'twist-and-lock replacement filter cartridges engineered for crisp '
          'taste and dependable year-round protection.',
    ),
  ];

  /// Minimum price in the current catalog (rounded down to a clean step).
  static double get minPrice =>
      products.map((p) => p.price).reduce((a, b) => a < b ? a : b);

  /// Maximum price in the current catalog.
  static double get maxPrice =>
      products.map((p) => p.price).reduce((a, b) => a > b ? a : b);

  /// Helper to find products belonging to a category ('all' returns everything).
  static List<Product> productsForCategory(String categoryId) {
    return products.where((p) => p.matchesCategory(categoryId)).toList();
  }

  /// Returns the display label for a category id.
  static String categoryName(String categoryId) {
    final category = categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => categories.first,
    );
    return category.name;
  }
}
