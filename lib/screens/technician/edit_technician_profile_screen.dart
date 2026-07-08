import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/localization_helpers.dart';
import '../../utils/location_data.dart';

class EditTechnicianProfileScreen extends StatefulWidget {
  const EditTechnicianProfileScreen({super.key});

  @override
  State<EditTechnicianProfileScreen> createState() => _EditTechnicianProfileScreenState();
}

class _EditTechnicianProfileScreenState extends State<EditTechnicianProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bioController = TextEditingController();
  final _cityController = TextEditingController();

  String? _selectedCategory;
  String? _selectedRegion;
  bool _isLoading = false;
  bool _isFetching = true;

  final List<String> _categories = [
    'Electrical', 'Plumbing', 'Carpentry', 'Mechanical',
    'ICT', 'Electronics', 'Solar', 'HVAC', 'Construction',
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentProfile();
  }

  Future<void> _loadCurrentProfile() async {
    final userId = Provider.of<AuthProvider>(context, listen: false).userId;
    if (userId == null) {
      setState(() => _isFetching = false);
      return;
    }
    try {
      final doc = await FirebaseFirestore.instance
          .collection('technicians')
          .doc(userId)
          .get();
      if (doc.exists && mounted) {
        final data = doc.data()!;
        setState(() {
          _selectedCategory = data['specialization'];
          _selectedRegion = data['location'];
          _bioController.text = data['description'] ?? '';
          _cityController.text = data['city'] ?? '';
          _isFetching = false;
        });
      } else {
        setState(() => _isFetching = false);
      }
    } catch (e) {
      setState(() => _isFetching = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your specialization')),
      );
      return;
    }

    setState(() => _isLoading = true);
    final userId = Provider.of<AuthProvider>(context, listen: false).userId;

    try {
      await FirebaseFirestore.instance.collection('technicians').doc(userId).set({
        'specialization': _selectedCategory,
        'location': _selectedRegion ?? '',
        'description': _bioController.text.trim(),
        'city': _cityController.text.trim(),
        'updated_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _bioController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: _isFetching
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Professional Information',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),

                    // Specialization dropdown
                    _buildLabel('Specialization'),
                    _buildDropdown(
                      context: context,
                      value: _selectedCategory,
                      hint: 'Select your specialization',
                      items: _categories,
                      onChanged: (v) => setState(() => _selectedCategory = v),
                      isCategory: true,
                    ),
                    const SizedBox(height: 16),

                    // Region dropdown
                    _buildLabel('Region'),
                    _buildDropdown(
                      context: context,
                      value: _selectedRegion,
                      hint: 'Select your region',
                      items: LocationData.regions,
                      onChanged: (v) {
                        setState(() {
                          _selectedRegion = v;
                          _cityController.text = ''; // Reset district
                        });
                      },
                      isRegion: true,
                    ),
                    const SizedBox(height: 16),

                    // District dropdown
                    if (_selectedRegion != null && _selectedRegion!.isNotEmpty) ...[
                      _buildLabel('District / Area'),
                      _buildDropdown(
                        context: context,
                        value: _cityController.text.isEmpty ? null : _cityController.text,
                        hint: 'Select your district',
                        items: LocationData.getDistricts(_selectedRegion!),
                        onChanged: (v) => setState(() => _cityController.text = v ?? ''),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Bio field
                    _buildLabel('Bio / Skills Description'),
                    TextFormField(
                      controller: _bioController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Describe your experience and skills...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => v != null && v.trim().length < 10
                          ? 'Please enter at least 10 characters'
                          : null,
                    ),
                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Text(
                                'Save Changes',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }

  Widget _buildDropdown({
    required BuildContext context,
    required String? value,
    required String hint,
    required List<String> items,
    required void Function(String?) onChanged,
    bool isRegion = false,
    bool isCategory = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderGray),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value != null && items.contains(value) ? value : null,
          hint: Text(hint),
          isExpanded: true,
          items: items.map((e) {
            String localizedText = e;
            if (isRegion) localizedText = LocalizationHelpers.getLocalizedRegion(context, e);
            if (isCategory) localizedText = LocalizationHelpers.getLocalizedCategory(context, e);
            return DropdownMenuItem(value: e, child: Text(localizedText));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
