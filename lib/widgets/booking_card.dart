 import 'package:flutter/material.dart';
import '../models/service_request.dart';
import '../utils/helpers.dart';

class BookingCard extends StatelessWidget {
  final ServiceRequest booking;
  final VoidCallback onTap;
  final Widget? action;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.action,
  });

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
        return Colors.blue;
      case 'in_progress':
        return Colors.purple;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            onTap: onTap,
            leading: CircleAvatar(
              // ignore: deprecated_member_use
              backgroundColor: _getStatusColor(booking.status).withOpacity(0.1),
              child: Icon(
                Icons.build,
                color: _getStatusColor(booking.status),
              ),
            ),
            title: Text(booking.title),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(booking.description),
                Text(
                  '${Helpers.formatDate(booking.preferredDate)} • ${booking.location}',
                  style: const TextStyle(fontSize: 12),
                ),
                if (booking.status == 'accepted' && booking.techLat != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.green),
                        const SizedBox(width: 4),
                        Text(
                          'Live Tracking Active',
                          style: TextStyle(fontSize: 12, color: Colors.green.shade700, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: _getStatusColor(booking.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                booking.status.toUpperCase(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: _getStatusColor(booking.status),
                ),
              ),
            ),
            isThreeLine: true,
          ),
          if (action != null) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: action!,
            ),
          ],
        ],
      ),
    );
  }
}
