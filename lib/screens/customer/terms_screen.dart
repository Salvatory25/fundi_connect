import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms & Conditions'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Terms and Conditions',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 16),
            _buildSection(
              '1. Acceptance of Terms',
              'By using FundConnect, you agree to these terms and conditions.',
            ),
            _buildSection(
              '2. User Responsibilities',
              'Users are responsible for providing accurate information and treating technicians with respect.',
            ),
            _buildSection(
              '3. Payment Terms',
              'Payments are processed securely through our platform. Service providers set their own rates.',
            ),
            _buildSection(
              '4. Cancellation Policy',
              'Cancellations must be made at least 2 hours before scheduled appointment time.',
            ),
            _buildSection(
              '5. Dispute Resolution',
              'Any disputes will be resolved through our customer support team first.',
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