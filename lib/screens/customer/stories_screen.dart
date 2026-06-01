import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';

class StoriesScreen extends StatelessWidget {
  const StoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Success Stories'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Customer Success Stories',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.darkText),
          ),
          const SizedBox(height: 16),
          _buildStoryCard(
            'John from Dar es Salaam',
            'Found a reliable electrician within minutes!',
            '⭐⭐⭐⭐⭐',
          ),
          _buildStoryCard(
            'Mary from Arusha',
            'The plumber arrived on time and fixed everything perfectly.',
            '⭐⭐⭐⭐⭐',
          ),
          _buildStoryCard(
            'Peter from Mwanza',
            'Great platform! Found an ICT expert for my office network setup.',
            '⭐⭐⭐⭐⭐',
          ),
          _buildStoryCard(
            'Sarah from Kilimanjaro',
            'Very professional technicians. Will definitely use again.',
            '⭐⭐⭐⭐⭐',
          ),
        ],
      ),
    );
  }

  Widget _buildStoryCard(String name, String story, String rating) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.darkText),
            ),
            const SizedBox(height: 8),
            Text(
              story,
              style: const TextStyle(fontSize: 14, color: AppColors.grayText),
            ),
            const SizedBox(height: 8),
            Text(
              rating,
              style: const TextStyle(fontSize: 14, color: AppColors.warningYellow),
            ),
          ],
        ),
      ),
    );
  }
}