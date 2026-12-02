class WishlistItem {
  const WishlistItem({
    required this.id,
    required this.name,
    required this.quantity,
  });

  final String id;
  final String name;
  final int quantity;

  factory WishlistItem.fromDoc(String id, Map<String, dynamic> data) {
    final q = data['quantity'];
    return WishlistItem(
      id: id,
      name: data['name'] as String? ?? '',
      quantity: q is int ? q : int.tryParse('$q') ?? 1,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'quantity': quantity,
      };
}
