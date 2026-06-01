import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_colors.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _completedJobs = [];
  double _totalEarnings = 0;
  double _monthEarnings = 0;
  int _totalJobs = 0;

  // Estimated earnings per job (you can make this dynamic later)
  static const double _estimatedPerJob = 35000;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchEarnings());
  }

  Future<void> _fetchEarnings() async {
    setState(() => _isLoading = true);
    final userId = Provider.of<AuthProvider>(context, listen: false).userId;
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('bookings')
          .where('technician_id', isEqualTo: userId)
          .where('status', isEqualTo: 'completed')
          .get();

      final now = DateTime.now();
      final jobs = snapshot.docs.map((doc) {
        final data = doc.data();
        return {...data, 'id': doc.id};
      }).toList();

      double total = jobs.length * _estimatedPerJob;
      double monthTotal = 0;

      for (final job in jobs) {
        final createdAtRaw = job['created_at'];
        DateTime? createdAt;
        if (createdAtRaw is Timestamp) {
          createdAt = createdAtRaw.toDate();
        } else if (createdAtRaw is String) {
          createdAt = DateTime.tryParse(createdAtRaw);
        }
        if (createdAt != null &&
            createdAt.month == now.month &&
            createdAt.year == now.year) {
          monthTotal += _estimatedPerJob;
        }
      }

      if (mounted) {
        setState(() {
          _completedJobs = jobs;
          _totalJobs = jobs.length;
          _totalEarnings = total;
          _monthEarnings = monthTotal;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching earnings: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: 'TSh ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Earnings'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchEarnings,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary Cards
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            'Total Earnings',
                            currency.format(_totalEarnings),
                            Icons.account_balance_wallet,
                            AppColors.primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryCard(
                            'This Month',
                            currency.format(_monthEarnings),
                            Icons.calendar_month,
                            Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildSummaryCard(
                      'Completed Jobs',
                      '$_totalJobs jobs',
                      Icons.check_circle_outline,
                      Colors.orange,
                      wide: true,
                    ),
                    const SizedBox(height: 28),

                    const Text(
                      'Completed Jobs',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),

                    if (_completedJobs.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Column(
                            children: [
                              Icon(Icons.work_off_outlined, size: 64, color: Colors.grey[300]),
                              const SizedBox(height: 16),
                              const Text(
                                'No completed jobs yet',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _completedJobs.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final job = _completedJobs[index];
                          final createdAtRaw = job['created_at'];
                          DateTime? date;
                          if (createdAtRaw is Timestamp) {
                            date = createdAtRaw.toDate();
                          } else if (createdAtRaw is String) {
                            date = DateTime.tryParse(createdAtRaw);
                          }

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.check, color: Colors.green),
                            ),
                            title: Text(
                              job['title'] ?? job['category_id'] ?? 'Service',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (job['location'] != null)
                                  Text(job['location'], style: const TextStyle(fontSize: 12)),
                                if (date != null)
                                  Text(
                                    DateFormat('MMM dd, yyyy').format(date),
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                              ],
                            ),
                            trailing: Text(
                              currency.format(_estimatedPerJob),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                                fontSize: 15,
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color,
      {bool wide = false}) {
    return Container(
      width: wide ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: color.withOpacity(0.8), fontSize: 12)),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
