import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/app_colors.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Us'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.contact_mail, size: 80, color: AppColors.primaryBlue),
          const SizedBox(height: 16),
          const Text(
            'Get in Touch',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.darkText),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'We\'d love to hear from you',
            style: TextStyle(fontSize: 14, color: AppColors.grayText),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          _buildContactCard(
            'Email Us',
            'salvatoryfibert2@gmail.com',
            Icons.email,
            () async {
              final Uri emailUri = Uri(scheme: 'mailto', path: 'salvatoryfibert2@gmail.com');
              if (await canLaunchUrl(emailUri)) await launchUrl(emailUri);
            },
          ),
          _buildContactCard(
            'Call Us',
            '+255 627 274 168',
            Icons.phone,
            () async {
              final Uri phoneUri = Uri(scheme: 'tel', path: '+255627274168');
              if (await canLaunchUrl(phoneUri)) await launchUrl(phoneUri);
            },
          ),
          _buildContactCard(
            'Visit Us',
            'Arusha, Tanzania',
            Icons.location_on,
            () {},
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.lightBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Column(
              children: [
                Text(
                  'Business Hours',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.darkText),
                ),
                SizedBox(height: 8),
                Text('Monday - Friday: 8:00 AM - 6:00 PM', style: TextStyle(color: AppColors.grayText)),
                Text('Saturday: 9:00 AM - 4:00 PM', style: TextStyle(color: AppColors.grayText)),
                Text('Sunday: Closed', style: TextStyle(color: AppColors.grayText)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(String title, String detail, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ListTile(
        leading: Icon(icon, size: 32, color: AppColors.primaryBlue),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.darkText)),
        subtitle: Text(detail, style: const TextStyle(color: AppColors.grayText)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}