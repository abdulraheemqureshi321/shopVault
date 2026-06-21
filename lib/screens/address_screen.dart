import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../config/constants.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/shared_widgets.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});
  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(title: const Text('My Addresses')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showAddDialog(context),
      ),
      body: Consumer<AuthProvider>(
        builder: (_, auth, __) {
          final addresses = auth.user?.addresses ?? [];
          if (addresses.isEmpty) {
            return const EmptyState(icon: Icons.location_on_outlined, title: 'No Addresses', subtitle: 'Add a shipping address');
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: addresses.length,
            itemBuilder: (_, i) {
              final addr = addresses[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bgCard, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: addr.isDefault ? AppColors.primary : AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(addr.fullName, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500, fontSize: 15))),
                        if (addr.isDefault) Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                          child: const Text('Default', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () async {
                            await ApiService().delete(ApiConstants.deleteAddress(addr.id), auth: true);
                            if (mounted) await auth.getProfile();
                          },
                          child: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(addr.formatted, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    Text(addr.phone, style: const TextStyle(color: AppColors.textHint, fontSize: 12)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameC = TextEditingController();
    final phoneC = TextEditingController();
    final streetC = TextEditingController();
    final cityC = TextEditingController();
    final stateC = TextEditingController();
    final zipC = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgSecondary,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(context).viewInsets.bottom + 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add Address', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              _field(nameC, 'Full Name'),
              _field(phoneC, 'Phone'),
              _field(streetC, 'Street'),
              Row(children: [Expanded(child: _field(cityC, 'City')), const SizedBox(width: 8), Expanded(child: _field(stateC, 'State'))]),
              _field(zipC, 'ZIP Code'),
              const SizedBox(height: 8),
              GradientButton(
                text: 'Save Address',
                onPressed: () async {
                  final api = ApiService();
                  await api.post(ApiConstants.addresses, auth: true, body: {
                    'fullName': nameC.text, 'phone': phoneC.text, 'street': streetC.text,
                    'city': cityC.text, 'state': stateC.text, 'zipCode': zipC.text, 'isDefault': false,
                  });
                  if (context.mounted) {
                    await context.read<AuthProvider>().getProfile();
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: c,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(hintText: hint, contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12)),
      ),
    );
  }
}
