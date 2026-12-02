class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.expiryDate,
    required this.category,
    this.status,
  });

  final String id;
  final String name;
  final int quantity;
  final String expiryDate;
  final String category;
  final String? status;

  /// Supports ISO, `d/m/y`, `d-m-y`, `m/yyyy`, `TBD`, and scanner output.
  static DateTime? parseExpiryDate(String raw) {
    final s = raw.trim();
    if (s.isEmpty || s == 'Not found' || s.toUpperCase() == 'TBD') {
      return null;
    }

    final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
    if (iso != null) {
      final y = int.tryParse(iso.group(1)!);
      final m = int.tryParse(iso.group(2)!);
      final d = int.tryParse(iso.group(3)!);
      if (y == null || m == null || d == null) return null;
      try {
        return DateTime(y, m, d);
      } catch (_) {
        return null;
      }
    }

    final dmySlash =
        RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{2,4})$').firstMatch(s);
    if (dmySlash != null) {
      final parsed = _tryDayMonthYear(
        dmySlash.group(1)!,
        dmySlash.group(2)!,
        dmySlash.group(3)!,
      );
      if (parsed != null) return parsed;
    }

    final dmyDash =
        RegExp(r'^(\d{1,2})-(\d{1,2})-(\d{2,4})$').firstMatch(s);
    if (dmyDash != null) {
      final parsed = _tryDayMonthYear(
        dmyDash.group(1)!,
        dmyDash.group(2)!,
        dmyDash.group(3)!,
      );
      if (parsed != null) return parsed;
    }

    final my = RegExp(r'^(\d{1,2})[/-](\d{4})$').firstMatch(s);
    if (my != null) {
      final m = int.tryParse(my.group(1)!);
      final y = int.tryParse(my.group(2)!);
      if (m == null || y == null || m < 1 || m > 12) return null;
      try {
        final last = DateTime(y, m + 1, 0);
        return DateTime(y, m, last.day);
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  static DateTime? _tryDayMonthYear(String dStr, String mStr, String yStr) {
    final d = int.tryParse(dStr);
    final m = int.tryParse(mStr);
    var y = int.tryParse(yStr);
    if (d == null || m == null || y == null) return null;
    if (y < 100) y += 2000;
    try {
      return DateTime(y, m, d);
    } catch (_) {
      return null;
    }
  }

  static String? statusFromExpiry(String expiryDate) {
    final parsed = parseExpiryDate(expiryDate);
    if (parsed == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final ed = DateTime(parsed.year, parsed.month, parsed.day);
    final diff = ed.difference(today).inDays;
    if (diff < 0) return 'Expired';
    if (diff <= 7) return 'Expiring soon';
    return null;
  }

  PantryItem copyWith({
    String? id,
    String? name,
    int? quantity,
    String? expiryDate,
    String? category,
    String? status,
  }) {
    return PantryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      expiryDate: expiryDate ?? this.expiryDate,
      category: category ?? this.category,
      status: status ?? this.status,
    );
  }

  factory PantryItem.fromJson(Map<String, dynamic> json) {
    final q = json['quantity'];
    return PantryItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      quantity: q is int ? q : int.tryParse('$q') ?? 0,
      expiryDate: json['expiry_date'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      status: json['status'] as String?,
    );
  }

  Map<String, dynamic> toBody() => {
        'name': name,
        'quantity': quantity,
        'expiry_date': expiryDate,
        'category': category,
      };
}
