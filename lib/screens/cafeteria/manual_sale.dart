import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/user.dart';
import '../../models/product.dart';
import '../../models/transaction.dart';
import '../Barcode_reader.dart';

class ManualSaleScreen extends StatefulWidget {
  const ManualSaleScreen({super.key});

  @override
  State<ManualSaleScreen> createState() => _ManualSaleScreenState();
}

class _ManualSaleScreenState extends State<ManualSaleScreen> {
  final _studentIdController = TextEditingController();
  final _passwordController = TextEditingController();

  List<Product> _products = [];
  final Map<Product, int> _selectedProducts = {}; // Product and quantity

  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final products = await DatabaseService().getProducts();
    setState(() => _products = products);
  }

  Future<void> _scanId() async {
    final scannedId = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BarcodeReader()),
    );
    if (scannedId != null) {
      _studentIdController.text = scannedId;
    }
  }

  double get _totalAmount {
    double total = 0.0;
    _selectedProducts.forEach((product, qty) {
      total += product.price * qty;
    });
    return total;
  }

  void _addProductToCart(Product product) {
    setState(() {
      if (_selectedProducts.containsKey(product)) {
        if (_selectedProducts[product]! < product.stock) {
          _selectedProducts[product] = _selectedProducts[product]! + 1;
        }
      } else {
        _selectedProducts[product] = 1;
      }
    });
  }

  void _removeProductFromCart(Product product) {
    setState(() {
      if (_selectedProducts.containsKey(product)) {
        if (_selectedProducts[product]! > 1) {
          _selectedProducts[product] = _selectedProducts[product]! - 1;
        } else {
          _selectedProducts.remove(product);
        }
      }
    });
  }

  Future<void> _processSale() async {
    setState(() {
      _errorMessage = '';
      _isLoading = true;
    });

    final student = await DatabaseService().getUser(_studentIdController.text);
    final cafeteria = await DatabaseService().getUser("Cafeteria");
    if (student == null || student.password != _passwordController.text) {
      setState(() {
        _errorMessage = 'Invalid student ID or password';
        _isLoading = false;
      });
      return;
    }

    if (_totalAmount > student.balance) {
      setState(() {
        _errorMessage = 'Insufficient balance';
        _isLoading = false;
      });
      return;
    }

    for (var entry in _selectedProducts.entries) {
      final product = entry.key;
      final quantity = entry.value;

      if (product.stock < quantity) {
        setState(() {
          _errorMessage = 'Insufficient stock for ${product.name}';
          _isLoading = false;
        });
        return;
      }
    }

    try {
      // Update user balance
      final updatedStudent = User(
        id: student.id,
        password: student.password,
        role: student.role,
        balance: student.balance - _totalAmount,
      );

      final updatedCafeteria = User(
        id: cafeteria!.id, // Assuming cafeteria ID is "Cafeteria"
        password: cafeteria.password,
        role: cafeteria.role,
        balance: cafeteria.balance + _totalAmount,
      );
      await DatabaseService().updateUser(updatedStudent);
      await DatabaseService().updateUser(updatedCafeteria);

      // Process each product in the cart
      for (var entry in _selectedProducts.entries) {
        final product = entry.key;
        final quantity = entry.value;

        // Update stock
        final updatedProduct = Product(
          id: product.id,
          name: product.name,
          price: product.price,
          stock: product.stock - quantity,
        );
        await DatabaseService().updateProduct(updatedProduct);

        // Insert multiple transaction rows (one per unit sold)
        for (int i = 0; i < quantity; i++) {
          final transaction = Transaction(
            id: 0,
            userId: student.id,
            type: 'sale',
            saleId: 'Cafeteria', // Assuming a static sale ID for cafeteria
            amount: product.price,
            productId: product.id,
            timestamp: DateTime.now().toIso8601String(),
          );
          await DatabaseService().insertTransaction(transaction);
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sale successful!')),
      );

      Navigator.pop(context);
    } catch (e) {
      setState(() {
        _errorMessage = 'Sale failed: $e';
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manual Sale')),
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student ID and password
            TextField(
              controller: _studentIdController,
              decoration: InputDecoration(
                labelText: 'Student ID',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: _scanId,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 20),

            // Product List
            Text('Available Products',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            ..._products.map((product) {
              return Card(
                child: ListTile(
                  title: Text('${product.name} (৳${product.price})'),
                  subtitle: Text('Stock: ${product.stock}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_shopping_cart),
                    onPressed: product.stock > 0
                        ? () => _addProductToCart(product)
                        : null,
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            // Selected Product Summary
            if (_selectedProducts.isNotEmpty) ...[
              Text('Selected Items',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              ..._selectedProducts.entries.map((entry) {
                return ListTile(
                  title: Text('${entry.key.name} x${entry.value}'),
                  subtitle: Text(
                      'Subtotal: ৳${(entry.key.price * entry.value).toStringAsFixed(2)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => _removeProductFromCart(entry.key)),
                      IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => _addProductToCart(entry.key)),
                    ],
                  ),
                );
              }),
              const Divider(),
              Text('Total: ৳${_totalAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ],

            const SizedBox(height: 20),

            if (_errorMessage.isNotEmpty)
              Text(_errorMessage, style: const TextStyle(color: Colors.red)),

            ElevatedButton.icon(
              onPressed:
                  _isLoading || _selectedProducts.isEmpty ? null : _processSale,
              icon: const Icon(Icons.shopping_bag),
              label: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Process Sale'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                backgroundColor: Colors.teal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
