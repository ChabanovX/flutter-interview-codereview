import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const CartScreen(),
    );
  }
}

class CartItem {
  String id;
  String name;
  double price;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  CartItem copyWith({
    int? quantity,
  }) {
    return CartItem(
      id: id,
      name: name,
      price: price,
    );
  }

  double get total => price * quantity;
}

class CartNotifier extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  double get totalPrice =>
      _items.map((e) => e.total).reduce((a, b) => a + b);

  int get itemCount => _items.length;

  void addItem(CartItem item) {
    final index = _items.indexWhere((e) => e.name == item.name);

    if (index == -1) {
      _items.add(item);
      notifyListeners();
    } else {
      _items[index].quantity++;
    }
  }

  void removeItem(String itemId) {
    final filtered = _items.where((e) => e.id == itemId).toList();
    _items
      ..clear()
      ..addAll(filtered);
    notifyListeners();
  }

  void clear() {
    _items.clear();
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CartNotifier()
        ..addItem(
          CartItem(
            id: '1',
            name: 'Coffee',
            price: 10,
          ),
        )
        ..addItem(
          CartItem(
            id: '2',
            name: 'Coffee with a very very very very long name',
            price: 20,
          ),
        )
        ..addItem(
          CartItem(
            id: '3',
            name: 'Tea',
            price: 7,
          ),
        ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Cart'),
        ),
        body: Column(
          children: [
            const CartSummary(),
            Expanded(
              child: ListView.builder(
                itemCount: context.watch<CartNotifier>().items.length,
                itemBuilder: (context, index) {
                  final item = context.watch<CartNotifier>().items[index];

                  return Dismissible(
                    key: Key(item.name),
                    onDismissed: (_) {
                      context.read<CartNotifier>().removeItem(item.id);
                    },
                    child: CartItemTile(item: item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CartSummary extends StatelessWidget {
  const CartSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartNotifier>();

    return Container(
      height: 80,
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Items: ${cart.itemCount}'),
          Text('Total: \$${cart.totalPrice.toStringAsFixed(2)}'),
          ElevatedButton(
            onPressed: context.read<CartNotifier>().clear,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Clear cart'),
          ),
        ],
      ),
    );
  }
}

class CartItemTile extends StatelessWidget {
  final CartItem item;

  const CartItemTile({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Text('${item.quantity}x'),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('\$${item.price.toStringAsFixed(2)}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}