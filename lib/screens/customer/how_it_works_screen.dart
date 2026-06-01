import 'package:flutter/material.dart';
import '../../../utils/app_colors.dart';

class HowItWorksScreen extends StatelessWidget {
  const HowItWorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('How It Works'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Getting Started with FundConnect',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 8),
            const Text(
              'Follow these simple steps to find the right technician for your needs',
              style: TextStyle(fontSize: 14, color: AppColors.grayText),
            ),
            const SizedBox(height: 32),
            
            _buildStep(
              number: '1',
              title: 'Search for a Service',
              description: 'Tell us what you need - electrical, plumbing, ICT, or any technical service. Use our search feature to find specific services in your area.',
              icon: Icons.search,
            ),
            _buildStep(
              number: '2',
              title: 'Browse Technician Profiles',
              description: 'Review verified technician profiles, check their ratings, read reviews from previous customers, and compare expertise.',
              icon: Icons.people,
            ),
            _buildStep(
              number: '3',
              title: 'Connect & Communicate',
              description: 'Chat directly with technicians to discuss your requirements, ask questions, and agree on pricing and timelines.',
              icon: Icons.chat,
            ),
            _buildStep(
              number: '4',
              title: 'Schedule the Service',
              description: 'Book a convenient time for the technician to visit your location and complete the job.',
              icon: Icons.calendar_today,
            ),
            _buildStep(
              number: '5',
              title: 'Receive Quality Service',
              description: 'Get professional service from verified experts. After completion, rate your experience to help others.',
              icon: Icons.star,
            ),
            
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.lightBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderGray),
              ),
              child: Column(
                children: [
                  const Icon(Icons.verified, size: 48, color: AppColors.primaryBlue),
                  const SizedBox(height: 12),
                  const Text(
                    'Why Choose FundConnect?',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText),
                  ),
                  const SizedBox(height: 12),
                  _buildBulletPoint('✓ 100% Verified Technicians'),
                  _buildBulletPoint('✓ Transparent Pricing'),
                  _buildBulletPoint('✓ Secure Payments'),
                  _buildBulletPoint('✓ 24/7 Customer Support'),
                  _buildBulletPoint('✓ Satisfaction Guaranteed'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep({required String number, required String title, required String description, required IconData icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 20, color: AppColors.primaryBlue),
                    const SizedBox(width: 8),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: const TextStyle(fontSize: 14, color: AppColors.grayText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontSize: 14, color: AppColors.darkText)),
    );
  }
}