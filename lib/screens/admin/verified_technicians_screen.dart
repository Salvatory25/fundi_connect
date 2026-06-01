import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/technician_provider.dart';
import '../../utils/app_colors.dart';
import '../../models/technician.dart';

class VerifiedTechniciansScreen extends StatelessWidget {
  const VerifiedTechniciansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TechnicianProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final verifiedTechs = provider.verifiedTechnicians;

        if (verifiedTechs.isEmpty) {
          return const Center(
            child: Text('No verified technicians found'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: verifiedTechs.length,
          itemBuilder: (context, index) {
            final tech = verifiedTechs[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                  child: const Icon(Icons.verified, color: Colors.green),
                ),
                title: Text(tech.user?.fullName ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${tech.specialization} • ${tech.location}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text(tech.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        const Icon(Icons.work, size: 14, color: AppColors.grayText),
                        const SizedBox(width: 2),
                        const Text('0'), // Replace '0' with jobs value when available in ER
                      ],
                    ),
                  ],
                ),
                onTap: () {
                  _showDetailsDialog(context, tech);
                },
              ),
            );
          },
        );
      },
    );
  }

  void _showDetailsDialog(BuildContext context, Technician tech) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tech.user?.fullName ?? 'Unknown'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Category', tech.specialization),
            const SizedBox(height: 8),
            _buildDetailRow('Location', tech.location),
            const SizedBox(height: 8),
            _buildDetailRow('Rating', tech.rating.toStringAsFixed(1)),
            const SizedBox(height: 8),
            _buildDetailRow('Jobs Completed', '0'), // Handle job count mapping
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
        Text(': $value'),
      ],
    );
  }
}