import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../widgets/booking_card.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sos_provider.dart';
import '../../providers/locale_provider.dart';
import '../../utils/app_colors.dart';
import '../chat_screen.dart';

class TechnicianBookingsScreen extends StatefulWidget {
  const TechnicianBookingsScreen({super.key});

  @override
  State<TechnicianBookingsScreen> createState() => _TechnicianBookingsScreenState();
}

class _TechnicianBookingsScreenState extends State<TechnicianBookingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.userId != null) {
        Provider.of<BookingProvider>(context, listen: false)
            .fetchBookings(auth.userId!, isTechnician: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isSwahili = localeProvider.locale.languageCode == 'sw';

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isSwahili ? 'Maombi ya Huduma' : 'Service Requests'),
          bottom: TabBar(
            tabs: [
              Tab(text: isSwahili ? 'Maombi' : 'Requests', icon: const Icon(Icons.mark_as_unread)),
              Tab(text: isSwahili ? 'Kazi Amilifu' : 'Active', icon: const Icon(Icons.play_arrow)),
              Tab(text: isSwahili ? 'Historia' : 'History', icon: const Icon(Icons.history)),
            ],
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
          ),
          backgroundColor: AppColors.primaryBlue,
          foregroundColor: Colors.white,
        ),
        body: Consumer<BookingProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final pendingBookings = provider.bookings
                .where((b) => b.status == 'pending')
                .toList();
            final activeBookings = provider.bookings
                .where((b) => b.status == 'accepted' || b.status == 'in_progress')
                .toList();
            final historyBookings = provider.bookings
                .where((b) => b.status == 'completed' || b.status == 'cancelled')
                .toList();

            return TabBarView(
              children: [
                _buildBookingList(
                  pendingBookings, 
                  isSwahili ? 'Hakuna maombi mapya ya huduma bado' : 'No new service requests yet'
                ),
                _buildBookingList(
                  activeBookings, 
                  isSwahili ? 'Hakuna kazi amilifu zinazoendelea sasa' : 'No active service requests in progress'
                ),
                _buildBookingList(
                  historyBookings, 
                  isSwahili ? 'Hakuna historia ya maombi ya huduma ya nyuma' : 'No past service request history'
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBookingList(List<dynamic> list, String emptyMessage) {
    if (list.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              Text(
                emptyMessage,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final booking = list[index];
        return BookingCard(
          booking: booking,
          onTap: () {
            _showUpdateStatusDialog(
              context,
              booking.id,
              booking.status,
              booking.clientId,
            );
          },
        );
      },
    );
  }

  void _showUpdateStatusDialog(BuildContext context, String requestId, String currentStatus, String clientId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('users').doc(clientId).get(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 150,
                child: Center(child: CircularProgressIndicator()),
              );
            }

            String clientName = 'Client';
            String clientPhone = '';
            String clientEmail = '';

            if (snapshot.hasData && snapshot.data!.exists) {
              final data = snapshot.data!.data() as Map<String, dynamic>;
              clientName = data['full_name'] ?? 'Client';
              clientPhone = data['phone'] ?? '';
              clientEmail = data['email'] ?? '';
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Client: $clientName',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  
                  // Contact Buttons
                  const Text('Contact Client', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildContactAction(
                        icon: Icons.phone,
                        label: 'Call',
                        color: Colors.green,
                        onPressed: clientPhone.isNotEmpty
                            ? () => _launchURL(context, 'tel:$clientPhone')
                            : null,
                      ),
                      _buildContactAction(
                        icon: Icons.message,
                        label: 'SMS',
                        color: Colors.orange,
                        onPressed: clientPhone.isNotEmpty
                            ? () => _launchURL(context, 'sms:$clientPhone')
                            : null,
                      ),
                      _buildContactAction(
                        icon: Icons.email,
                        label: 'Email',
                        color: Colors.blue,
                        onPressed: clientEmail.isNotEmpty
                            ? () => _launchURL(context, 'mailto:$clientEmail')
                            : null,
                      ),
                      _buildContactAction(
                        icon: Icons.chat,
                        label: 'Chat',
                        color: Colors.purple,
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                receiverId: clientId,
                                receiverName: clientName,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  const Text('Update Request Status', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 8),
                  if (currentStatus == 'pending') ...[
                    _buildStatusOption(ctx, requestId, 'accepted', 'Accept Request', Colors.blue),
                    _buildStatusOption(ctx, requestId, 'cancelled', 'Reject Request', Colors.red),
                  ] else if (currentStatus == 'accepted') ...[
                    _buildStatusOption(ctx, requestId, 'completed', 'Mark as Completed', Colors.green),
                    _buildStatusOption(ctx, requestId, 'cancelled', 'Cancel Request', Colors.red),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final auth = Provider.of<AuthProvider>(context, listen: false);
                          final sos = Provider.of<SosProvider>(context, listen: false);
                          final messenger = ScaffoldMessenger.of(context);
                          
                          // Close dialog first
                          Navigator.pop(ctx);
                          
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Sending SOS Alert...')),
                          );
                          
                          final success = await sos.triggerSOS(
                            userId: auth.userId ?? '',
                            userName: auth.userName ?? 'Unknown Tech',
                            role: auth.userRole ?? 'technician',
                            phone: '', // Can pull from tech profile if available
                          );
                          
                          if (success) {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('SOS Alert Sent! Admins have been notified.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.warning, size: 28),
                        label: const Text('EMERGENCY SOS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text('This request is $currentStatus and cannot be updated.',
                          style: const TextStyle(color: Colors.grey)),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildContactAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 60,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: onPressed != null ? color.withOpacity(0.1) : Colors.grey.withOpacity(0.1),
              child: Icon(icon, color: onPressed != null ? color : Colors.grey, size: 20),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: onPressed != null ? Colors.black87 : Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchURL(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        throw 'Could not launch $urlString';
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to perform action: $e')),
        );
      }
    }
  }

  Widget _buildStatusOption(BuildContext context, String requestId, String status, String label, Color color) {
    return ListTile(
      leading: Icon(Icons.check_circle_outline, color: color),
      title: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      onTap: () async {
        Navigator.pop(context);
        final isSwahili = Provider.of<LocaleProvider>(this.context, listen: false).locale.languageCode == 'sw';
        final messenger = ScaffoldMessenger.of(this.context);
        final success = await Provider.of<BookingProvider>(this.context, listen: false)
            .updateBookingStatus(requestId, status);
        if (success) {
          String messageText;
          if (status == 'accepted') {
            messageText = isSwahili 
                ? 'Ombi limekubaliwa! Limehamishwa hadi kichupo cha Kazi Amilifu.' 
                : 'Request accepted! Moved to Active tab.';
          } else if (status == 'cancelled') {
            messageText = isSwahili 
                ? 'Ombi limekataliwa! Limehamishwa hadi kichupo cha Historia.' 
                : 'Request rejected! Moved to History tab.';
          } else if (status == 'completed') {
            messageText = isSwahili 
                ? 'Kazi imekamilika! Limehamishwa hadi kichupo cha Historia.' 
                : 'Job marked as completed! Moved to History tab.';
          } else {
            messageText = isSwahili 
                ? 'Hali imesasishwa kuwa $status' 
                : 'Status updated to $status';
          }

          messenger.showSnackBar(
            SnackBar(
              content: Text(messageText),
              backgroundColor: AppColors.primaryBlue,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
    );
  }
}
