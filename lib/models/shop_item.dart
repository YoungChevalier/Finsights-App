class ShopItem {
  final str id;
  final str name;
  final str description;
  final int coinPrice;
  final double realMoneyPrice;

  ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.coinPrice,
    required this.realMoneyPrice,
  });

  factory ShopItem.fromJson(Map<str, dynamic> json) {
    return ShopItem(
      id: json['item_id'],
      name: json['name'],
      description: json['description'],
      coinPrice: json['coin_price'],
      realMoneyPrice: (json['real_money_price'] as num).toDouble(),
    );
  }
}
