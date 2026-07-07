import 'package:flutter/material.dart';
import '../models/shop_item.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({Key? key}) : super(key: key);

  @override
  _ShopScreenState createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  // Mock data for UI purposes until API is fully connected in the app
  List<ShopItem> shopItems = [
    ShopItem(
      id: "theme_cyberpunk",
      name: "Cyberpunk City",
      description: "Neon lights and flying cars. Transform your city!",
      coinPrice: 500,
      realMoneyPrice: 49.0,
    ),
    ShopItem(
      id: "theme_retro",
      name: "Retro 80s",
      description: "Synthwave vibes and pixel art goodness.",
      coinPrice: 300,
      realMoneyPrice: 29.0,
    ),
    ShopItem(
      id: "theme_forest",
      name: "Enchanted Forest",
      description: "Nature takes back the city. Very zen.",
      coinPrice: 800,
      realMoneyPrice: 99.0,
    ),
  ];

  int currentCoins = 1000; // Mock current user coins

  void _purchaseItem(ShopItem item) {
    if (currentCoins >= item.coinPrice) {
      setState(() {
        currentCoins -= item.coinPrice;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully unlocked ${item.name}!')),
      );
      // In real app, call POST /api/v1/shop/purchase
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Not enough coins! Play to save & earn more.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cosmetic Shop'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                '💰 $currentCoins',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12.0),
            color: Colors.amber.shade100,
            width: double.infinity,
            child: const Text(
              "Disclaimer: Play-to-Save, not Pay-to-Win! 🎮\nAll purchases are strictly cosmetic. They provide zero gameplay advantage.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16.0),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: shopItems.length,
              itemBuilder: (context, index) {
                final item = shopItems[index];
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Expanded(
                          child: Placeholder(color: Colors.deepPurple), // Image placeholder
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.description,
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () => _purchaseItem(item),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber,
                            foregroundColor: Colors.black,
                          ),
                          child: Text('Buy: 🪙 ${item.coinPrice}'),
                        ),
                        const SizedBox(height: 4),
                        OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Real-money purchases coming soon.')),
                            );
                          },
                          child: Text('Buy: ₹${item.realMoneyPrice}'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
