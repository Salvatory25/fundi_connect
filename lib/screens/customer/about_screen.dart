import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Us'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Column(
                children: [
                  Icon(Icons.handyman, size: 80, color: AppColors.primaryBlue),
                  SizedBox(height: 16),
                  Text(
                    'FundConnect',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.darkText),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Connecting Tanzania\'s Best Technical Talent',
                    style: TextStyle(fontSize: 16, color: AppColors.grayText),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Our Mission',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 8),
            const Text(
              'To revolutionize the way Tanzanians access technical services by providing a trusted, efficient, and user-friendly platform that connects customers with verified professional technicians.',
              style: TextStyle(fontSize: 14, color: AppColors.grayText),
            ),
            const SizedBox(height: 24),
            const Text(
              'Our Vision',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 8),
            const Text(
              'To become Tanzania\'s most trusted and preferred platform for technical services, empowering local technicians and providing customers with reliable, quality service at their fingertips.',
              style: TextStyle(fontSize: 14, color: AppColors.grayText),
            ),
            const SizedBox(height: 24),
            const Text(
              'Our Values',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 16),
            _buildValueCard('Trust', 'We verify every technician to ensure you get reliable service.'),
            _buildValueCard('Quality', 'Committed to connecting you with the best professionals.'),
            _buildValueCard('Innovation', 'Continuously improving our platform to serve you better.'),
            _buildValueCard('Community', 'Building a stronger technical service community in Tanzania.'),
          ],
        ),
      ),
    );
  }

  Widget _buildValueCard(String title, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(fontSize: 14, color: AppColors.grayText),
            ),
          ],
        ),
      ),
    );
  }
}