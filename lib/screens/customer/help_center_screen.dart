import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help Center'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText),
          ),
          const SizedBox(height: 16),
          _buildFaqItem(
            'How do I find a technician?',
            'Use the search bar on the home page, select your service type and location, then browse through available technicians.',
          ),
          _buildFaqItem(
            'Are technicians verified?',
            'Yes, all technicians on FundConnect go through a verification process to ensure they are qualified professionals.',
          ),
          _buildFaqItem(
            'How do I book a service?',
            'Once you find a technician you like, click on their profile and use the "Book Now" button to schedule an appointment.',
          ),
          _buildFaqItem(
            'How do I contact support?',
            'You can reach us via email at salvatoryfibert2@gmail.com or call us at +255 627 274 168.',
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.darkText),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(answer, style: const TextStyle(color: AppColors.grayText)),
          ),
        ],
      ),
    );
  }
}