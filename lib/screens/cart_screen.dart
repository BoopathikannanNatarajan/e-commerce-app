import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../models/address.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  Address? _selectedAddress;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _nameCtrl = TextEditingController(text: auth.name);
    if (auth.addresses.isNotEmpty) _selectedAddress = auth.addresses.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _addOrEditAddressDialog({Address? edit}) async {
    final labelCtrl = TextEditingController(text: edit?.label ?? 'Home');
    final streetCtrl = TextEditingController(text: edit?.street ?? '');
    final cityCtrl = TextEditingController(text: edit?.city ?? '');
    final pinCtrl = TextEditingController(text: edit?.pincode ?? '');

    final auth = Provider.of<AuthProvider>(context, listen: false);

    final res = await showDialog<Address?>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(edit == null ? 'Add address' : 'Edit address'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(controller: labelCtrl, decoration: const InputDecoration(labelText: 'Label (Home/Work)')),
              const SizedBox(height: 8),
              TextFormField(controller: streetCtrl, decoration: const InputDecoration(labelText: 'Street / Area')),
              const SizedBox(height: 8),
              TextFormField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City')),
              const SizedBox(height: 8),
              TextFormField(controller: pinCtrl, decoration: const InputDecoration(labelText: 'Pincode')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(null), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final id = edit?.id ?? DateTime.now().toIso8601String();
              final a = Address(
                id: id,
                label: labelCtrl.text.trim(),
                street: streetCtrl.text.trim(),
                city: cityCtrl.text.trim(),
                pincode: pinCtrl.text.trim(),
              );
              Navigator.of(ctx).pop(a);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (res != null) {
      if (edit == null) {
        await auth.addAddress(res);
      } else {
        await auth.updateAddress(res);
      }
      setState(() => _selectedAddress = res);
    }
  }

  Future<void> _placeOrder() async {
    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select or add an address')));
      return;
    }
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final cart = Provider.of<CartProvider>(context, listen: false);
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter recipient name')));
      return;
    }
    setState(() => _placing = true);
    try {
      final orderId = await cart.placeOrder(
        userId: auth.userId ?? '',
        recipientName: _nameCtrl.text.trim(),
        deliveryAddress: _selectedAddress!.toMap(),
      );
      await auth.updateUserProfile(auth.name, auth.email, auth.phone, address: _selectedAddress!.street);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order placed: $orderId')));
        Navigator.of(context).pop();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order error: $e')));
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Items: ${cart.itemCount}'),
                Text('Subtotal: ₹${cart.itemsTotal.toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Recipient name')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<Address?>(

                    isExpanded: true,
                    value: _selectedAddress,
                    hint: const Text('Select delivery address'),
                    items: [
                      ...auth.addresses.map((a) => DropdownMenuItem(value: a, child: Text('${a.label} • ${a.street}, ${a.city} (${a.pincode})'))),
                    ],
                    onChanged: (v) => setState(() => _selectedAddress = v),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(onPressed: () => _addOrEditAddressDialog(), icon: const Icon(Icons.add_location_alt)),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: cart.items.values.map((c) {
                  return ListTile(
                    leading: c.imageUrl != null ? Image.network(c.imageUrl!, width: 48, height: 48, fit: BoxFit.cover) : null,
                    title: Text(c.name),
                    subtitle: Text('₹${c.price} × ${c.qty}'),
                    trailing: Text('₹${(c.price * c.qty).toStringAsFixed(2)}'),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Text('Delivery: ₹${cart.deliveryTotal.toStringAsFixed(2)}'),
            const SizedBox(height: 8),
            Text('Total: ₹${cart.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _placing ? null : _placeOrder,
                child: _placing ? const CircularProgressIndicator(color: Colors.white) : const Text('Place order'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}