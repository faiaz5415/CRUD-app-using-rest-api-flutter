import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../utils/urls.dart';

class UpdateProductScreen extends StatefulWidget {
  final String productId;

  const UpdateProductScreen({super.key, required this.productId});

  @override
  State<UpdateProductScreen> createState() => _UpdateProductScreenState();
}

class _UpdateProductScreenState extends State<UpdateProductScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _imageController = TextEditingController();

  bool _isUpdating = false;

  /// ✅ Update product using REST API
  Future<void> _updateProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUpdating = true);

    try {
      Uri uri = Uri.parse("${Urls.updateProductUrl}/${widget.productId}");

      final body = jsonEncode({
        "ProductName": _nameController.text.trim(),
        "ProductCode": _codeController.text.trim(),
        "Qty": int.tryParse(_quantityController.text.trim()) ?? 0,
        "UnitPrice": int.tryParse(_priceController.text.trim()) ?? 0,
        "TotalPrice": (int.tryParse(_quantityController.text.trim()) ?? 0) *
            (int.tryParse(_priceController.text.trim()) ?? 0),
        "Img": _imageController.text.trim(),
      });

      final response = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(' Product updated successfully!')),
          );
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(' Failed: ${decoded['message']}')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('️ Server error: ${response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('️ Error: $e')),
      );
    }

    setState(() => _isUpdating = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Product'),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Product Name',
                    labelText: 'Product Name',
                  ),
                  validator: (v) =>
                  v!.isEmpty ? 'Please enter product name' : null,
                ),
                TextFormField(
                  controller: _codeController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: '54ek12I3',
                    labelText: 'Product Code',
                  ),
                  validator: (v) =>
                  v!.isEmpty ? 'Please enter product code' : null,
                ),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: '50',
                    labelText: 'Product Quantity',
                  ),
                  validator: (v) =>
                  v!.isEmpty ? 'Please enter quantity' : null,
                ),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: '500',
                    labelText: 'Product Price',
                  ),
                  validator: (v) => v!.isEmpty ? 'Please enter price' : null,
                ),
                TextFormField(
                  controller: _imageController,
                  decoration: const InputDecoration(
                    hintText: 'Image URL',
                    labelText: 'Image URL',
                  ),
                  validator: (v) => v!.isEmpty ? 'Please enter image URL' : null,
                ),
                const SizedBox(height: 18),
                _isUpdating
                    ? const CircularProgressIndicator()
                    : FilledButton(
                  onPressed: _updateProduct,
                  child: const Text('Update Product'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    super.dispose();
  }
}
