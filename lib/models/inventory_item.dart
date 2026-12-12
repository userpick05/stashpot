import 'package:cloud_firestore/cloud_firestore.dart';

/// The four built-in storage locations, stored as these exact string keys
/// (matches pre-1.2.0 data, which saved the old enum's `.name`). Households can
/// add their own custom locations on top of these; a custom location's key is
/// simply its display name.
const List<String> kBuiltInLocationKeys = ['fridge', 'freezer', 'pantry', 'other'];

// New items default to "Other" rather than "Pantry": Amy found everything
// silently landing in Pantry confusing, and "Other" reads as "not sorted yet".
const String kDefaultLocationKey = 'other';

// Display labels for these keys live in lib/core/utils/labels.dart
// (`locationLabelOf`) so they can be localized — the keys above are what's
// stored in Firestore and must never be translated.

enum ItemCategory {
  fruit, // legacy — merged into produce (1.19.0); reads back as produce
  vegetable, // legacy — merged into produce (1.19.0); reads back as produce
  meat,
  dairy,
  bakery,
  pantry, // dry goods
  frozen,
  beverages,
  snacks,
  household,
  personalCare,
  produce, // fruit + vegetables (the two were merged in 1.19.0)
  other,
}

/// Parses a stored or model-supplied category name (case-insensitive). Fruit
/// and Vegetable were merged into Produce, so those old values read back as
/// [ItemCategory.produce] — every screen then shows and groups them as Produce,
/// and the item is saved as produce the next time it's edited.
ItemCategory parseItemCategory(String? name,
    {ItemCategory fallback = ItemCategory.other}) {
  final n = name?.trim().toLowerCase();
  if (n == null || n.isEmpty) return fallback;
  if (n == 'fruit' || n == 'vegetable' || n == 'vegetables') {
    return ItemCategory.produce;
  }
  for (final c in ItemCategory.values) {
    if (c.name.toLowerCase() == n) return c;
  }
  return fallback;
}

/// Categories offered when adding/editing an item. Fruit and Vegetable are no
/// longer offered — they were merged into Produce.
const List<ItemCategory> kPickableCategories = [
  ItemCategory.produce,
  ItemCategory.meat,
  ItemCategory.dairy,
  ItemCategory.bakery,
  ItemCategory.pantry,
  ItemCategory.frozen,
  ItemCategory.beverages,
  ItemCategory.snacks,
  ItemCategory.household,
  ItemCategory.personalCare,
  ItemCategory.other,
];

// Category display labels live in lib/core/utils/labels.dart
// (`categoryLabelOf`) so they can be localized. The enum's `.name` is what's
// stored in Firestore and must never be translated.

class InventoryItem {
  final String id;
  final String name;
  final String? barcode;
  final String? imageUrl;
  final ItemCategory category;

  /// A user-defined food type. When set, it overrides [category] for display,
  /// grouping and sorting; [category] is left at [ItemCategory.other]. Null =
  /// use the built-in [category]. Mirrors how custom locations work.
  final String? customCategory;

  final double quantity;
  final String unit;
  final DateTime? expiryDate;
  final String location; // built-in key or a custom location name
  final String? store; // where it's bought — used to group shopping lists
  final String? notes;

  /// Archived items are kept but out of stock: they drop off the Stash List and
  /// out of the pantry cross-checks, but stay available as quick-add options
  /// when building the shopping list. Re-stocking one un-archives it.
  final bool archived;

  final DateTime addedAt;
  final String addedBy;

  const InventoryItem({
    required this.id,
    required this.name,
    this.barcode,
    this.imageUrl,
    required this.category,
    this.customCategory,
    required this.quantity,
    required this.unit,
    this.expiryDate,
    required this.location,
    this.store,
    this.notes,
    this.archived = false,
    required this.addedAt,
    required this.addedBy,
  });

  factory InventoryItem.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return InventoryItem(
      id: doc.id,
      name: d['name'] as String,
      barcode: d['barcode'] as String?,
      imageUrl: d['imageUrl'] as String?,
      category: parseItemCategory(d['category'] as String?),
      customCategory: (d['customCategory'] as String?)?.trim().isNotEmpty == true
          ? (d['customCategory'] as String).trim()
          : null,
      quantity: (d['quantity'] as num?)?.toDouble() ?? 1.0,
      unit: d['unit'] as String? ?? 'item',
      expiryDate: (d['expiryDate'] as Timestamp?)?.toDate(),
      location: (d['location'] as String?)?.trim().isNotEmpty == true
          ? (d['location'] as String).trim()
          : kDefaultLocationKey,
      store: d['store'] as String?,
      notes: d['notes'] as String?,
      archived: d['archived'] as bool? ?? false,
      addedAt: (d['addedAt'] as Timestamp).toDate(),
      addedBy: d['addedBy'] as String,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        if (barcode != null) 'barcode': barcode,
        if (imageUrl != null) 'imageUrl': imageUrl,
        'category': category.name,
        if (customCategory != null) 'customCategory': customCategory,
        'quantity': quantity,
        'unit': unit,
        if (expiryDate != null) 'expiryDate': Timestamp.fromDate(expiryDate!),
        'location': location,
        if (store != null) 'store': store,
        if (notes != null) 'notes': notes,
        if (archived) 'archived': true,
        'addedAt': Timestamp.fromDate(addedAt),
        'addedBy': addedBy,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  InventoryItem copyWith({double? quantity, String? location, bool? archived}) =>
      InventoryItem(
        id: id,
        name: name,
        barcode: barcode,
        imageUrl: imageUrl,
        category: category,
        customCategory: customCategory,
        quantity: quantity ?? this.quantity,
        unit: unit,
        expiryDate: expiryDate,
        location: location ?? this.location,
        store: store,
        notes: notes,
        archived: archived ?? this.archived,
        addedAt: addedAt,
        addedBy: addedBy,
      );

  // Days until expiry: negative = already expired
  int? get daysUntilExpiry {
    if (expiryDate == null) return null;
    return expiryDate!.difference(DateTime.now()).inDays;
  }

  bool get isExpired => daysUntilExpiry != null && daysUntilExpiry! < 0;
  bool get expiresSoon => daysUntilExpiry != null && daysUntilExpiry! >= 0 && daysUntilExpiry! <= 3;
  bool get expiresThisWeek => daysUntilExpiry != null && daysUntilExpiry! > 3 && daysUntilExpiry! <= 7;
}
