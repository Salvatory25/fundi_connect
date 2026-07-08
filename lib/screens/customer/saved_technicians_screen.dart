import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/wishlist_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/technician_card.dart';
import '../../utils/app_colors.dart';
import 'technician_details.dart';

class SavedTechniciansScreen extends StatefulWidget {
  const SavedTechniciansScreen({super.key});

  @override
  State<SavedTechniciansScreen> createState() => _SavedTechniciansScreenState();
}

class _SavedTechniciansScreenState extends State<SavedTechniciansScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.userId != null) {
        Provider.of<WishlistProvider>(context, listen: false)
            .fetchFavorites(auth.userId!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Technicians'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Consumer<WishlistProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: AppColors.grayText),
                  const SizedBox(height: 16),
                  Text('Error: ${provider.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final auth = Provider.of<AuthProvider>(context, listen: false);
                      if (auth.userId != null) {
                        provider.fetchFavorites(auth.userId!);
                      }
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.favoriteTechnicians.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text(
                    'No saved technicians yet',
                    style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Save your favorite technicians to find them later',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: provider.favoriteTechnicians.length,
            itemBuilder: (context, index) {
              final tech = provider.favoriteTechnicians[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TechnicianCard(
                  technician: tech,
                  onTap: () {
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TechnicianDetailsScreen(technician: tech),
                      ),
                    ).then((_) {
                      // Refresh wishlist on return
                      if (mounted && auth.userId != null) {
                        provider.fetchFavorites(auth.userId!);
                      }
                    });
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
