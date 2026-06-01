import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/technician_provider.dart';
import '../../utils/app_colors.dart';

class PendingTechniciansScreen extends StatefulWidget {
  const PendingTechniciansScreen({super.key});

  @override
  State<PendingTechniciansScreen> createState() => _PendingTechniciansScreenState();
}

class _PendingTechniciansScreenState extends State<PendingTechniciansScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch technicians to process
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TechnicianProvider>(context, listen: false).fetchTechnicians();
    });
  }

  void _verifyTechnician(String id) {
    Provider.of<TechnicianProvider>(context, listen: false).verifyTechnician(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Technician verified successfully!'), backgroundColor: Colors.green),
    );
  }

  void _rejectTechnician(String id) {
    Provider.of<TechnicianProvider>(context, listen: false).rejectTechnician(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Technician rejected'), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TechnicianProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final pendingTechs = provider.pendingTechnicians;

        if (pendingTechs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 80, color: Colors.green),
                SizedBox(height: 16),
                Text('No pending technicians', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('All technicians have been reviewed'),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pendingTechs.length,
          itemBuilder: (context, index) {
            final tech = pendingTechs[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
                  child: const Icon(Icons.person, color: AppColors.primaryBlue),
                ),
                title: Text(tech.user?.fullName ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${tech.specialization} • ${tech.location}'),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDetailRow(Icons.email, 'Email', tech.user?.email ?? 'N/A'),
                        const SizedBox(height: 8),
                        _buildDetailRow(Icons.phone, 'Phone', tech.user?.phone ?? 'N/A'),
                        const SizedBox(height: 8),
                        _buildDetailRow(Icons.work, 'Category', tech.specialization),
                        const SizedBox(height: 8),
                        _buildDetailRow(Icons.location_on, 'Location', tech.location),
                        const SizedBox(height: 8),
                        _buildDetailRow(Icons.description, 'Bio', tech.description),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => _verifyTechnician(tech.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text('Verify Technician'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _rejectTechnician(tech.id),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                ),
                                child: const Text('Reject'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.grayText),
        const SizedBox(width: 8),
        SizedBox(
          width: 80,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        ),
        Expanded(child: Text(value, style: const TextStyle(color: AppColors.grayText))),
      ],
    );
  }
}