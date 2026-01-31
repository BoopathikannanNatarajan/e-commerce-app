import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/address.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _showEditDialog(AuthProvider auth) {
    _nameCtrl.text = auth.name;
    _emailCtrl.text = auth.email;
    _phoneCtrl.text = auth.phone;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit profile'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 8),
              TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 8),
              TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final name = _nameCtrl.text.trim();
              final email = _emailCtrl.text.trim();
              final phone = _phoneCtrl.text.trim();
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name required')));
                return;
              }
              try {
                await auth.updateUserProfile(name, email, phone);
                Navigator.of(ctx).pop();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddressDialog({Address? edit}) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final labelCtrl = TextEditingController(text: edit?.label ?? 'Home');
    final streetCtrl = TextEditingController(text: edit?.street ?? '');
    final cityCtrl = TextEditingController(text: edit?.city ?? '');
    final pinCtrl = TextEditingController(text: edit?.pincode ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(edit == null ? 'Add address' : 'Edit address'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: labelCtrl, decoration: const InputDecoration(labelText: 'Label')),
              const SizedBox(height: 8),
              TextField(controller: streetCtrl, decoration: const InputDecoration(labelText: 'Street / Area')),
              const SizedBox(height: 8),
              TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'City')),
              const SizedBox(height: 8),
              TextField(controller: pinCtrl, decoration: const InputDecoration(labelText: 'Pincode')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final addr = Address(
                id: edit?.id ?? DateTime.now().toIso8601String(),
                label: labelCtrl.text.trim(),
                street: streetCtrl.text.trim(),
                city: cityCtrl.text.trim(),
                pincode: pinCtrl.text.trim(),
              );
              try {
                if (edit == null) {
                  await auth.addAddress(addr);
                } else {
                  await auth.updateAddress(addr);
                }
                Navigator.of(ctx).pop();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    final displayName = auth.name.isNotEmpty ? auth.name : (auth.phone.isNotEmpty ? auth.phone : 'Guest');

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: auth.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(radius: 36, child: Text(displayName.isNotEmpty ? displayName[0].toUpperCase() : '?')),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Hi, $displayName', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(auth.email.isNotEmpty ? auth.email : auth.phone),
                        ]),
                      ),
                      ElevatedButton(onPressed: () => _showEditDialog(auth), child: const Text('Edit')),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [const Text('Saved addresses', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)), ElevatedButton(onPressed: () => _showAddressDialog(), child: const Text('Add'))],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: auth.addresses.length,
                      itemBuilder: (ctx, i) {
                        final a = auth.addresses[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            title: Text('${a.label} • ${a.street}'),
                            subtitle: Text('${a.city} • ${a.pincode}'),
                            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                              IconButton(icon: const Icon(Icons.edit), onPressed: () => _showAddressDialog(edit: a)),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () async {
                                  try {
                                    await auth.removeAddress(a.id);
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                                  }
                                },
                              ),
                            ]),
                          ),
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