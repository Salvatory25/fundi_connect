import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy Policy',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 16),
            _buildSection(
              'Information We Collect',
              'We collect personal information including name, contact details, location, and service preferences.',
            ),
            _buildSection(
              'How We Use Your Information',
              'Your information helps us connect you with technicians, process payments, and improve our services.',
            ),
            _buildSection(
              'Data Protection',
              'We implement security measures to protect your personal information from unauthorized access.',
            ),
            _buildSection(
              'Third-Party Sharing',
              'We do not sell your personal information to third parties without your consent.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(fontSize: 14, color: AppColors.grayText),
          ),
        ],
      ),
    );
  }
}