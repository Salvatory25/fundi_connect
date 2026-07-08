import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../providers/technician_provider.dart';
import '../../providers/notification_provider.dart';
import '../../services/location_service.dart';
import '../../utils/app_colors.dart';
import 'technician_bookings.dart';
import 'earnings_screen.dart';
import 'technician_profile.dart';
import 'edit_technician_profile_screen.dart';
import '../customer/chat_list_screen.dart';
import '../notification_screen.dart';
import 'dart:async';

class TechnicianDashboard extends StatefulWidget {
  const TechnicianDashboard({super.key});

  @override
  State<TechnicianDashboard> createState() => _TechnicianDashboardState();
}

class _TechnicianDashboardState extends State<TechnicianDashboard> {
  int _selectedIndex = 0;
  StreamSubscription? _locationSubscription;
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    _startLocationTracking();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.userId != null) {
        Provider.of<NotificationProvider>(context, listen: false)
            .startListening(auth.userId!);
      }
    });
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    super.dispose();
  }

  void _startLocationTracking() {
    final techProvider = Provider.of<TechnicianProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final techId = authProvider.userId;

    if (techId != null) {
      _locationSubscription = _locationService.onLocationChanged().listen((locationData) {
        if (locationData.latitude != null && locationData.longitude != null) {
          techProvider.updateLocation(techId, locationData.latitude!, locationData.longitude!);
        }
      });
    }
  }

  List<Widget> get _screens => [
    const TechnicianHomeTab(),
    const TechnicianBookingsScreen(),
    const ChatListScreen(),
    const EarningsScreen(),
    const TechnicianProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.grayText,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.work_outline), label: 'Jobs'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.monetization_on_outlined), label: 'Earnings'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

// ─── Technician Home Tab ─────────────────────────────────────────────────────

class TechnicianHomeTab extends StatefulWidget {
  const TechnicianHomeTab({super.key});

  @override
  State<TechnicianHomeTab> createState() => _TechnicianHomeTabState();
}

class _TechnicianHomeTabState extends State<TechnicianHomeTab> {
  bool _isAvailable = true;
  int _completedJobs = 0;
  int _activeJobs = 0;
  int _pendingJobs = 0;
  List<Map<String, dynamic>> _recentBookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchDashboardData());
  }

  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);
    final userId = Provider.of<AuthProvider>(context, listen: false).userId;
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      // Fetch availability
      final techDoc = await FirebaseFirestore.instance
          .collection('technicians')
          .doc(userId)
          .get();
      if (techDoc.exists && mounted) {
        setState(() {
          _isAvailable = techDoc.data()?['is_available'] ?? true;
        });
      }

      // Fetch all bookings for this technician
      final bookingsSnap = await FirebaseFirestore.instance
          .collection('bookings')
          .where('technician_id', isEqualTo: userId)
          .get();

      int completed = 0, active = 0, pending = 0;
      final List<Map<String, dynamic>> recent = [];

      for (final doc in bookingsSnap.docs) {
        final data = {...doc.data(), 'id': doc.id};
        final status = data['status'] ?? '';
        if (status == 'completed') completed++;
        if (status == 'accepted') active++;
        if (status == 'pending') pending++;
        recent.add(data);
      }

      // Sort by created_at desc and take last 5
      recent.sort((a, b) {
        final aDate = _toDate(a['created_at']) ?? DateTime(2000);
        final bDate = _toDate(b['created_at']) ?? DateTime(2000);
        return bDate.compareTo(aDate);
      });

      if (mounted) {
        setState(() {
          _completedJobs = completed;
          _activeJobs = active;
          _pendingJobs = pending;
          _recentBookings = recent.take(5).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching dashboard: $e');
      setState(() => _isLoading = false);
    }
  }

  DateTime? _toDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  Future<void> _toggleAvailability(bool value) async {
    final userId = Provider.of<AuthProvider>(context, listen: false).userId;
    if (userId == null) return;
    setState(() => _isAvailable = value);
    try {
      await FirebaseFirestore.instance
          .collection('technicians')
          .doc(userId)
          .update({'is_available': value});
    } catch (e) {
      setState(() => _isAvailable = !value); // revert on error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update availability')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final name = authProvider.userName ?? 'Technician';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, notificationProvider, child) {
              final count = notificationProvider.unreadCount;
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Colors.white),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotificationScreen()),
                      );
                    },
                  ),
                  if (count > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(minWidth: 14, minHeight: 14),
                        child: Text(
                          '$count',
                          style: const TextStyle(color: Colors.white, fontSize: 8),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Provider.of<NotificationProvider>(context, listen: false).stopListening();
              authProvider.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome + Availability Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryBlue, AppColors.heroOverlay],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back,',
                      style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Availability Toggle
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isAvailable ? Icons.check_circle : Icons.cancel,
                            color: _isAvailable ? Colors.greenAccent : Colors.redAccent,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isAvailable ? 'Available for Jobs' : 'Not Available',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 12),
                          Switch(
                            value: _isAvailable,
                            onChanged: _toggleAvailability,
                            activeColor: Colors.greenAccent,
                            inactiveThumbColor: Colors.redAccent,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Stats Row
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else ...[
                Row(
                  children: [
                    Expanded(child: _buildStatCard('Completed', '$_completedJobs', Icons.check_circle, Colors.green)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildStatCard('Active', '$_activeJobs', Icons.pending_actions, Colors.orange)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildStatCard('Pending', '$_pendingJobs', Icons.hourglass_empty, AppColors.primaryBlue)),
                  ],
                ),
                const SizedBox(height: 24),

                // Recent Jobs
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Recent Job Requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (_recentBookings.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          Icon(Icons.inbox, size: 64, color: Colors.grey[300]),
                          const SizedBox(height: 12),
                          const Text('No jobs yet', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                else
                  ...(_recentBookings.map((job) => _buildJobCard(job))),

                const SizedBox(height: 12),
                // Edit Profile shortcut
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EditTechnicianProfileScreen()),
                  ).then((_) => _fetchDashboardData()),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Edit Profile'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: const TextStyle(fontSize: 11, color: AppColors.grayText), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildJobCard(Map<String, dynamic> job) {
    final status = job['status'] ?? 'pending';
    Color statusColor;
    switch (status) {
      case 'completed': statusColor = Colors.green; break;
      case 'accepted': statusColor = AppColors.primaryBlue; break;
      case 'cancelled': statusColor = Colors.red; break;
      default: statusColor = Colors.orange;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(Icons.work_outline, color: AppColors.primaryBlue),
        title: Text(job['title'] ?? job['category_id'] ?? 'Service', style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(job['location'] ?? '', style: const TextStyle(fontSize: 12)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            status[0].toUpperCase() + status.substring(1),
            style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}