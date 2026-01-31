import 'package:flutter/material.dart';

class ProductTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final double price;
  final String imageUrl;
  final VoidCallback? onAdd;

  const ProductTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.imageUrl,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl,
                  width: 84,
                  height: 84,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    width: 84,
                    height: 84,
                    color: Colors.grey.shade200,
                    child: Icon(Icons.photo, size: 36),
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    SizedBox(height: 6),
                    Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                    SizedBox(height: 8),
                    Text("₹${price.toStringAsFixed(2)}", style: Theme.of(context).textTheme.titleLarge),
                  ],
                ),
              ),
              Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: onAdd,
                    icon: Icon(Icons.add_shopping_cart),
                    label: Text("Add"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}