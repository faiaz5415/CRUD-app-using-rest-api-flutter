import 'package:flutter/material.dart';
import '../models/products.dart';
import '../screens/update_product_screen.dart';

class ProductItem extends StatelessWidget {
  final Product product;
  final void Function(String productId)? onDelete; // ✅ callback

  const ProductItem({
    super.key,
    required this.product,
    this.onDelete, // ✅ optional
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        radius: 25,
        backgroundColor: Colors.grey[200],
        child: ClipOval(
          child: Image.network(
            product.image,
            fit: BoxFit.cover,
            width: 50,
            height: 50,
            errorBuilder: (_, __, ___) => const Icon(Icons.error_outline),
          ),
        ),
      ),
      title: Text(product.name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Code ${product.code}'),
          Row(
            spacing: 16,
            children: [
              Text('Quantity: ${product.quantity}'),
              Text('Unit Price: ${product.unitPrice}'),
            ],
          ),
        ],
      ),
      trailing: PopupMenuButton<ProductsOption>(
        onSelected: (ProductsOption selectedOption) {
          if (selectedOption == ProductsOption.delete) {
            // ✅ call the delete callback from HomeScreen
            onDelete?.call(product.id);
          } else if (selectedOption == ProductsOption.update) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    UpdateProductScreen(productId: product.id),
              ),
            );
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(
              value: ProductsOption.update, child: Text('Update')),
          PopupMenuItem(
              value: ProductsOption.delete, child: Text('Delete')),
        ],
      ),
    );
  }
}


enum ProductsOption { update, delete }
