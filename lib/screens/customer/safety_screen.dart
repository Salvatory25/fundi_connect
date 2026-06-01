import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Guidelines'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Safety First',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.darkText),
          ),
          const SizedBox(height: 16),
          _buildSafetyTip(
            'Verify Technician Credentials',
            'Always check the technician\'s verification badge and read customer reviews before hiring.',
            Icons.verified,
          ),
          _buildSafetyTip(
            'Meet in Safe Locations',
            'For initial consultations, meet in public places or have someone present during the service visit.',
            Icons.location_city,
          ),
          _buildSafetyTip(
            'Discuss Pricing Upfront',
            'Always agree on pricing before work begins to avoid misunderstandings.',
            Icons.attach_money,
          ),
          _buildSafetyTip(
            'Report Suspicious Behavior',
            'If something feels wrong, report the technician immediately using our support system.',
            Icons.report,
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyTip(String title, String description, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 40, color: AppColors.primaryBlue),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 14, color: AppColors.grayText),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}