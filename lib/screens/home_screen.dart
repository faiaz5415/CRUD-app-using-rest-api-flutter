import 'dart:convert';
import 'package:crud_api_app/models/products.dart';
import 'package:crud_api_app/utils/urls.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../widgets/product_item.dart';
import 'add_new_product_screen.dart';
import 'update_product_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> _productList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _getProductList();
  }


  Future<void> _getProductList() async {
    setState(() => _isLoading = true);

    try {
      final uri = Uri.parse(Urls.getProductsUrl);
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final decodedJson = jsonDecode(response.body);
        List<Product> loadedProducts = [];

        for (Map<String, dynamic> productJson in decodedJson['data']) {
          Product product = Product();
          product.id = productJson['_id'];
          product.name = productJson['ProductName'];
          product.code = productJson['ProductCode'];
          product.image = productJson['Img'];
          product.quantity = productJson['Qty'];
          product.unitPrice = productJson['UnitPrice'];
          product.totalPrice = productJson['TotalPrice'];

          loadedProducts.add(product);
        }

        _productList = loadedProducts.reversed.toList();
      } else {
        debugPrint('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching products: $e');
    }

    setState(() => _isLoading = false);
  }


  Future<void> _deleteProduct(String productId, int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this product?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Delete')),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final uri = Uri.parse(Urls.deleteProductUrls(productId));
      print('Deleting product with GET request: $uri');


      final response = await http.get(uri);

      print('GET for delete status: ${response.statusCode}');
      print('GET for delete body: ${response.body}');

      if (response.statusCode == 200) {
        setState(() {
          _productList.removeAt(index);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Product deleted successfully!')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text(
                    'Failed to delete product: ${response.statusCode}\n${response.body}')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting product: $e')),
        );
      }
    }
  }

  Future<void> _refreshProducts() async {
    await _getProductList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product List'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 25),
            child: IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Refresh Products',
              onPressed: _refreshProducts,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _refreshProducts,
        child: _productList.isEmpty
            ? const Center(child: Text('No products available'))
            : ListView.separated(
          itemCount: _productList.length,
          itemBuilder: (context, index) {
            return ProductItem(
              product: _productList[index],
              onDelete: (id) => _deleteProduct(id, index),
            );
          },
          separatorBuilder: (context, index) =>
          const Divider(indent: 70, endIndent: 40),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddNewProductScreen()),
          );
          _refreshProducts();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
