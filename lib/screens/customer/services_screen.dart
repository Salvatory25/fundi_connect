import 'package:flutter/material.dart';
import 'technician_list_page.dart';
import '../../utils/app_colors.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Services'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: const ServicesGrid(),
    );
  }
}

class ServicesGrid extends StatelessWidget {
  const ServicesGrid({super.key});

  final List<Map<String, dynamic>> services = const [
    {'name': 'Electrical', 'fullName': 'Electrical Technicians', 'icon': Icons.electrical_services, 'category': 'Electrical'},
    {'name': 'Plumbing', 'fullName': 'Plumbing Technicians', 'icon': Icons.plumbing, 'category': 'Plumbing'},
    {'name': 'Carpentry', 'fullName': 'Carpentry Technicians', 'icon': Icons.handyman, 'category': 'Carpentry'},
    {'name': 'Mechanical', 'fullName': 'Mechanical Technicians', 'icon': Icons.build, 'category': 'Mechanical'},
    {'name': 'ICT', 'fullName': 'ICT Technicians', 'icon': Icons.computer, 'category': 'ICT'},
    {'name': 'Electronics', 'fullName': 'Electronics Technicians', 'icon': Icons.devices, 'category': 'Electronics'},
    {'name': 'Solar', 'fullName': 'Solar Technicians', 'icon': Icons.wb_sunny, 'category': 'Solar'},
    {'name': 'HVAC', 'fullName': 'HVAC Technicians', 'icon': Icons.ac_unit, 'category': 'HVAC'},
    {'name': 'Construction', 'fullName': 'Construction Technicians', 'icon': Icons.construction, 'category': 'Construction'},
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.9,  // Taller cards for two-line text
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        return _buildServiceCard(
          context,
          service['fullName'] as String,
          service['icon'] as IconData,
          service['category'] as String,
        );
      },
    );
  }

  Widget _buildServiceCard(BuildContext context, String title, IconData icon, String category) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TechnicianListPage(category: category),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 38, color: AppColors.primaryBlue),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: AppColors.darkText,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Verified',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}