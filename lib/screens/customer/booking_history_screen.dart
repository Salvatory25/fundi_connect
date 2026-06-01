import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/booking_card.dart';
import 'leave_review_screen.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.userId != null) {
        Provider.of<BookingProvider>(context, listen: false).fetchBookings(auth.userId!);
      }
    });
  }

  Future<void> _navigateToReview(BuildContext context, String requestId, String technicianId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    String technicianName = 'Technician';
    try {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(technicianId).get();
      if (userDoc.exists) {
        technicianName = userDoc.data()?['full_name'] ?? 'Technician';
      }
    } catch (e) {
      debugPrint("Error fetching technician name: $e");
    }

    if (context.mounted) {
      Navigator.pop(context); // Dismiss loading dialog
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LeaveReviewScreen(
            requestId: requestId,
            technicianId: technicianId,
            technicianName: technicianName,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Booking History')),
      body: Consumer<BookingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.bookings.isEmpty) {
            return const Center(
              child: Text('You have no booking history yet.'),
            );
          }

          return ListView.builder(
            itemCount: provider.bookings.length,
            itemBuilder: (context, index) {
              final booking = provider.bookings[index];
              final isCompleted = booking.status == 'completed';

              return BookingCard(
                booking: booking,
                onTap: () {},
                action: isCompleted
                    ? SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.star_rate, size: 18),
                          label: const Text('Leave a Review'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber[700],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => _navigateToReview(context, booking.id, booking.technicianId),
                        ),
                      )
                    : null,
              );
            },
          );
        },
      ),
    );
  }
}
