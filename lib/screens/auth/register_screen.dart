import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../utils/app_colors.dart';
import 'login_screen.dart';
import '../../providers/auth_provider.dart';
import '../../providers/technician_provider.dart';
import 'package:provider/provider.dart';
import '../../models/technician.dart';
import '../customer/home_screen.dart';

class RegisterScreen extends StatefulWidget {
  final String userType;
  const RegisterScreen({super.key, required this.userType});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Common fields
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Technician specific fields
  final _locationController = TextEditingController();
  final _cityController = TextEditingController();
  String? _selectedCategory;
  final _bioController = TextEditingController();
  
  // Certificate upload fields
  final List<Map<String, dynamic>> _certificates = [];
  final _certificateNameController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;

  final List<String> _categories = [
    'Electrical', 'Plumbing', 'Carpentry', 'Mechanical',
    'ICT', 'Electronics', 'Solar', 'HVAC', 'Construction',
  ];

  final List<String> _regions = [
    'Arusha', 'Dar es Salaam', 'Kilimanjaro', 'Mwanza',
    'Tanga', 'Mbeya', 'Morogoro', 'Zanzibar',
  ];

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickCertificate() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    
    if (image != null) {
      setState(() {
        _certificates.add({
          'name': _certificateNameController.text.isEmpty 
              ? 'Certificate ${_certificates.length + 1}' 
              : _certificateNameController.text,
          'file': File(image.path),
        });
        _certificateNameController.clear();
      });
    }
  }

  void _removeCertificate(int index) {
    setState(() {
      _certificates.removeAt(index);
    });
  }

  void _showAddCertificateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Certificate'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _certificateNameController,
              decoration: const InputDecoration(
                labelText: 'Certificate Name',
                hintText: 'e.g., Electrical License - Level 3',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _pickCertificate,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Certificate Image'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (_certificateNameController.text.isNotEmpty) {
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter certificate name')),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.userType == 'Technician') {
      if (_locationController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your region')),
        );
        return;
      }
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your technician category')),
        );
        return;
      }
      if (_certificates.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please upload at least one certificate for verification')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      final success = await authProvider.register(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        fullName: _fullNameController.text.trim(),
        phone: _phoneController.text.trim(),
        role: widget.userType.toLowerCase(),
      );

      if (success && widget.userType == 'Technician') {
        if (!mounted) return;
        final techProvider = Provider.of<TechnicianProvider>(context, listen: false);
        final technician = Technician(
          id: authProvider.userId!,
          userId: authProvider.userId!,
          specialization: _selectedCategory!,
          location: _locationController.text,
          experience: '1 year',
          description: _bioController.text,
          isVerified: false,
          rating: 0.0,
          createdAt: DateTime.now(),
        );
        // Fire and forget so the UI navigates instantly
        techProvider.registerTechnician(technician);
      }

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.userType == 'Technician' 
                    ? 'Registration successful! Wait for admin verification.' 
                    : 'Registration successful! Welcome.',
              ),
              backgroundColor: Colors.green,
            ),
          );
          
          if (widget.userType == 'Technician') {
            // Technicians must wait for admin verification, redirect them to the customer dashboard/home screen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
            );
          } else {
            // Clients go to home
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const CustomerHomeScreen()),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Registration failed'), backgroundColor: Colors.red),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryBlue, AppColors.heroOverlay],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.handyman, size: 40, color: AppColors.primaryBlue),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.userType == 'Technician' ? 'Register as Technician' : 'Create Client Account',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  widget.userType == 'Technician' ? Icons.build : Icons.person,
                                  size: 16,
                                  color: AppColors.primaryBlue,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  widget.userType == 'Technician' ? 'Technician Account' : 'Client Account',
                                  style: const TextStyle(fontSize: 12, color: AppColors.primaryBlue),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          _buildTextField(_fullNameController, 'Full Name', Icons.person_outline),
                          const SizedBox(height: 12),
                          _buildTextField(_phoneController, 'Phone Number', Icons.phone_outlined, keyboardType: TextInputType.phone),
                          const SizedBox(height: 12),
                          _buildTextField(_emailController, 'Email Address', Icons.email_outlined, keyboardType: TextInputType.emailAddress,
                            validator: (v) => v?.isEmpty == true ? 'Enter email' : (!v!.contains('@') ? 'Invalid email' : null)),
                          const SizedBox(height: 12),
                          _buildPasswordField(_passwordController, 'Password', _isPasswordVisible, 
                            () => setState(() => _isPasswordVisible = !_isPasswordVisible)),
                          const SizedBox(height: 12),
                          _buildTextField(_confirmPasswordController, 'Confirm Password', Icons.lock_outline, obscureText: !_isPasswordVisible,
                            validator: (v) => v != _passwordController.text ? 'Passwords do not match' : null),
                          const SizedBox(height: 12),

                          if (widget.userType == 'Technician') ...[
                            const Divider(),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.info_outline, size: 16, color: AppColors.primaryBlue),
                                  SizedBox(width: 8),
                                  Text('Professional Information', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildDropdown(_locationController, 'Select Region', _regions),
                            const SizedBox(height: 12),
                            _buildTextField(_cityController, 'City/Area', Icons.location_city),
                            const SizedBox(height: 12),
                            _buildDropdownValue(_selectedCategory, 'Select Category', _categories, (v) => setState(() => _selectedCategory = v)),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _bioController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: 'Bio / Skills',
                                hintText: 'Describe your skills and experience...',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                            const SizedBox(height: 16),

                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.verified, size: 16, color: Colors.orange),
                                  SizedBox(width: 8),
                                  Expanded(child: Text('Upload Certificates (Required)', style: TextStyle(fontSize: 12, color: Colors.orange))),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            if (_certificates.isNotEmpty) ...[
                              const Text('Uploaded:', style: TextStyle(fontWeight: FontWeight.w500)),
                              const SizedBox(height: 8),
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _certificates.length,
                                itemBuilder: (context, index) => ListTile(
                                  leading: const Icon(Icons.description, color: AppColors.primaryBlue),
                                  title: Text(_certificates[index]['name']),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _removeCertificate(index),
                                  ),
                                ),
                              ),
                            ],
                            OutlinedButton.icon(
                              onPressed: _showAddCertificateDialog,
                              icon: const Icon(Icons.add_photo_alternate),
                              label: const Text('Add Certificate'),
                              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 45)),
                            ),
                            const SizedBox(height: 8),
                            const Text('JPG, PNG, PDF. Max 5MB each', style: TextStyle(fontSize: 10, color: AppColors.grayText)),
                          ],
                          const SizedBox(height: 24),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlue,
                                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                                  : Text(widget.userType == 'Technician' ? 'Register as Technician' : 'Create Client Account'),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Already have an account? "),
                              TextButton(
                                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                                child: const Text('Login', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController c, String l, IconData i, {TextInputType keyboardType = TextInputType.text, bool obscureText = false, String? Function(String?)? validator}) {
    return TextFormField(
      controller: c,
      keyboardType: keyboardType,
      obscureText: obscureText,
      decoration: InputDecoration(labelText: l, prefixIcon: Icon(i), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      validator: validator ?? (v) => v?.isEmpty == true ? 'Enter $l' : null,
    );
  }

  Widget _buildPasswordField(TextEditingController c, String l, bool isVisible, VoidCallback onToggle) {
    return TextFormField(
      controller: c,
      obscureText: !isVisible,
      decoration: InputDecoration(
        labelText: l,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(icon: Icon(isVisible ? Icons.visibility_off : Icons.visibility), onPressed: onToggle),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (v) => v?.isEmpty == true ? 'Enter $l' : null,
    );
  }

  Widget _buildDropdown(TextEditingController c, String hint, List<String> items) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.borderGray), borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: c.text.isEmpty ? null : c.text,
          hint: Text(hint),
          isExpanded: true,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => c.text = v ?? ''),
        ),
      ),
    );
  }

  Widget _buildDropdownValue(String? value, String hint, List<String> items, Function(String?) onChanged) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.borderGray), borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint),
          isExpanded: true,
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
