import 'dart:convert';

enum WishPriority {
  high(3, 'High'),
  medium(2, 'Medium'),
  low(1, 'Low');

  const WishPriority(this.weight, this.label);
  final int weight;
  final String label;

  static WishPriority fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'high':
      case 'p1':
      case '3':
        return WishPriority.high;
      case 'low':
      case 'p3':
      case '1':
        return WishPriority.low;
      case 'medium':
      case 'p2':
      case '2':
      default:
        return WishPriority.medium;
    }
  }
}

enum WishCategory {
  audio('Audio', 'violet'),
  home('Home & Plant', 'mint'),
  outdoors('Outdoors', 'peach'),
  travel('Travel', 'mint'),
  creative('Creative', 'violet'),
  smallJoys('Small Joys', 'peach'),
  tech('Tech & Desk', 'violet'),
  general('General', 'peach');

  const WishCategory(this.label, this.tone);
  final String label;
  final String tone;

  static WishCategory fromString(String? value) {
    final normalized = (value ?? '').toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    switch (normalized) {
      case 'audio':
      case 'headphones':
      case 'music':
        return WishCategory.audio;
      case 'home':
      case 'plant':
      case 'homeplant':
      case 'decor':
        return WishCategory.home;
      case 'outdoors':
      case 'bike':
      case 'fitness':
      case 'sport':
        return WishCategory.outdoors;
      case 'travel':
      case 'adventure':
      case 'trip':
        return WishCategory.travel;
      case 'creative':
      case 'camera':
      case 'art':
      case 'photo':
        return WishCategory.creative;
      case 'smalljoys':
      case 'coffee':
      case 'treat':
      case 'food':
        return WishCategory.smallJoys;
      case 'tech':
      case 'techdesk':
      case 'keyboard':
      case 'gadget':
      case 'pc':
        return WishCategory.tech;
      default:
        return WishCategory.general;
    }
  }
}

enum WishSortMode {
  priority('Priority'),
  easiest('Easiest'),
  priceLow('Lowest'),
  priceHigh('Highest'),
  mcpAdded('MCP');

  const WishSortMode(this.label);
  final String label;
}

class WishItem {
  const WishItem({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.priority,
    required this.category,
    required this.createdAt,
    this.isAcquired = false,
    this.acquiredAt,
    this.addedByAgent,
    this.sortRank = 0,
  });

  final String id;
  final String title;
  final String description;
  final double price;
  final WishPriority priority;
  final WishCategory category;
  final DateTime createdAt;
  final bool isAcquired;
  final DateTime? acquiredAt;
  final String? addedByAgent;
  final int sortRank;

  bool get isFromMcp => addedByAgent != null && addedByAgent!.trim().isNotEmpty;

  WishItem copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    WishPriority? priority,
    WishCategory? category,
    DateTime? createdAt,
    bool? isAcquired,
    DateTime? acquiredAt,
    bool clearAcquiredAt = false,
    String? addedByAgent,
    int? sortRank,
  }) {
    return WishItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isAcquired: isAcquired ?? this.isAcquired,
      acquiredAt: clearAcquiredAt ? null : (acquiredAt ?? this.acquiredAt),
      addedByAgent: addedByAgent ?? this.addedByAgent,
      sortRank: sortRank ?? this.sortRank,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'priority': priority.name,
        'category': category.name,
        'createdAt': createdAt.toIso8601String(),
        'isAcquired': isAcquired,
        'acquiredAt': acquiredAt?.toIso8601String(),
        'addedByAgent': addedByAgent,
        'sortRank': sortRank,
      };

  factory WishItem.fromJson(Map<String, dynamic> json) {
    return WishItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled wish',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      priority: WishPriority.fromString(json['priority']?.toString()),
      category: WishCategory.fromString(json['category']?.toString()),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isAcquired: json['isAcquired'] as bool? ?? false,
      acquiredAt: DateTime.tryParse(json['acquiredAt'] as String? ?? ''),
      addedByAgent: json['addedByAgent'] as String?,
      sortRank: (json['sortRank'] as num?)?.toInt() ?? 0,
    );
  }

  String toPrettyJson() => const JsonEncoder.withIndent('  ').convert(toJson());
}
