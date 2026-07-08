import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/technician_provider.dart';
import '../../../widgets/technician_card.dart';
import '../../../utils/app_colors.dart';
import 'technician_details.dart';
import 'technician_map_screen.dart';

class TechnicianListPage extends StatelessWidget {
  final String category;
  const TechnicianListPage({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TechnicianProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider.fetchTechnicians(category: category);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('$category Technicians'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TechnicianMapScreen(
                    category: category,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<TechnicianProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.technicians.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(child: Text('Error: ${provider.error}'));
          }
          if (provider.technicians.isEmpty) {
            return const Center(
                child: Text('No technicians found in this category'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: provider.technicians.length,
            itemBuilder: (context, index) {
              final tech = provider.technicians[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TechnicianCard(
                  technician: tech,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            TechnicianDetailsScreen(technician: tech)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}