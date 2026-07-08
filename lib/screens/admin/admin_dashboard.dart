import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/app_colors.dart';
import 'pending_technicians_screen.dart';
import 'verified_technicians_screen.dart';
import 'all_users_screen.dart';
import 'manager_withdrawals_screen.dart';
import '../../providers/sos_provider.dart';
import '../notification_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const AdminHomeScreen(),
    const PendingTechniciansScreen(),
    const VerifiedTechniciansScreen(),
    const AllUsersScreen(),
    const ManagerWithdrawalsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _preInitializeTempApp();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.userId != null) {
        Provider.of<NotificationProvider>(context, listen: false)
            .startListening(auth.userId!);
      }
    });
  }

  void _preInitializeTempApp() {
    Future.delayed(Duration.zero, () async {
      try {
        final FirebaseApp defaultApp = Firebase.app();
        final FirebaseOptions options = defaultApp.options;
        await Firebase.initializeApp(
          name: 'temp_admin_app',
          options: options,
        );
        debugPrint("Secondary Firebase App pre-initialized successfully");
      } catch (e) {
        debugPrint("Secondary Firebase App pre-initialization notice: $e");
      }
    });
  }

  final List<String> _titles = [
    'Admin Dashboard',
    'Pending Technicians',
    'Verified Technicians',
    'All Users',
    'Payout Requests',
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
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
      drawer: _buildDrawer(),
      body: _screens[_selectedIndex],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: AppColors.primaryBlue,
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.admin_panel_settings, size: 50, color: AppColors.primaryBlue),
                ),
                const SizedBox(height: 10),
                Text(
                  Provider.of<AuthProvider>(context).userName ?? 'Admin',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text('Administrator', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              setState(() => _selectedIndex = 0);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.pending_actions),
            title: const Text('Pending Technicians'),
            onTap: () {
              setState(() => _selectedIndex = 1);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.verified),
            title: const Text('Verified Technicians'),
            onTap: () {
              setState(() => _selectedIndex = 2);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('All Users'),
            onTap: () {
              setState(() => _selectedIndex = 3);
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text('Payout Requests'),
            onTap: () {
              setState(() => _selectedIndex = 4);
              Navigator.pop(context);
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              Provider.of<NotificationProvider>(context, listen: false).stopListening();
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
    );
  }
}

class AdminActivity {
  final String title;
  final DateTime timestamp;
  final IconData icon;
  final Color color;

  AdminActivity({
    required this.title,
    required this.timestamp,
    required this.icon,
    required this.color,
  });
}

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _totalUsers = 0;
  int _totalTechnicians = 0;
  int _pendingTechnicians = 0;
  bool _isLoading = true;
  List<AdminActivity> _activities = [];

  StreamSubscription<QuerySnapshot>? _usersSubscription;
  StreamSubscription<QuerySnapshot>? _techsSubscription;
  StreamSubscription<QuerySnapshot>? _bookingsSubscription;
  StreamSubscription<QuerySnapshot>? _txSubscription;

  List<DocumentSnapshot> _usersDocs = [];
  List<DocumentSnapshot> _recentBookingsDocs = [];
  List<DocumentSnapshot> _recentTxDocs = [];

  @override
  void initState() {
    super.initState();
    _subscribeToStreams();
  }

  void _subscribeToStreams() {
    _usersSubscription = FirebaseFirestore.instance.collection('users').snapshots().listen((snapshot) {
      if (mounted) {
        setState(() {
          _usersDocs = snapshot.docs;
          _totalUsers = snapshot.docs.length;
          _updateActivities();
          _isLoading = false;
        });
      }
    }, onError: (e) {
      debugPrint("Error in users stream: $e");
    });

    _techsSubscription = FirebaseFirestore.instance.collection('technicians').snapshots().listen((snapshot) {
      if (mounted) {
        int pending = 0;
        for (var doc in snapshot.docs) {
          final data = doc.data();
          final isVerified = data['is_verified'] == 1 || data['is_verified'] == true || data['is_verified'] == 'Yes';
          if (!isVerified) {
            pending++;
          }
        }
        setState(() {
          _totalTechnicians = snapshot.docs.length;
          _pendingTechnicians = pending;
          _isLoading = false;
        });
      }
    }, onError: (e) {
      debugPrint("Error in techs stream: $e");
    });

    _bookingsSubscription = FirebaseFirestore.instance
        .collection('bookings')
        .orderBy('created_at', descending: true)
        .limit(3)
        .snapshots()
        .listen((snapshot) {
      if (mounted) {
        setState(() {
          _recentBookingsDocs = snapshot.docs;
          _updateActivities();
          _isLoading = false;
        });
      }
    }, onError: (e) {
      debugPrint("Error in bookings stream: $e");
    });

    _txSubscription = FirebaseFirestore.instance
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .limit(3)
        .snapshots()
        .listen((snapshot) {
      if (mounted) {
        setState(() {
          _recentTxDocs = snapshot.docs;
          _updateActivities();
          _isLoading = false;
        });
      }
    }, onError: (e) {
      debugPrint("Error in transactions stream: $e");
    });
  }

  void _updateActivities() {
    final List<AdminActivity> temp = [];

    // 1. Process recent users from _usersDocs
    final sortedUsers = List<DocumentSnapshot>.from(_usersDocs);
    sortedUsers.sort((a, b) {
      final aData = a.data() as Map<String, dynamic>? ?? {};
      final bData = b.data() as Map<String, dynamic>? ?? {};
      final aDateStr = aData['created_at'] ?? '';
      final bDateStr = bData['created_at'] ?? '';
      final aDate = DateTime.tryParse(aDateStr) ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bDate = DateTime.tryParse(bDateStr) ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    for (var doc in sortedUsers.take(3)) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      DateTime? date = DateTime.tryParse(data['created_at'] ?? '');
      if (date != null) {
        temp.add(AdminActivity(
          title: 'New user registered: ${data['full_name']} (${data['role']})',
          timestamp: date,
          icon: Icons.person_add,
          color: Colors.blue,
        ));
      }
    }

    // 2. Process recent bookings
    for (var doc in _recentBookingsDocs) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      DateTime? date = DateTime.tryParse(data['created_at'] ?? '');
      if (date != null) {
        temp.add(AdminActivity(
          title: 'New booking: ${data['title']} (${data['status']})',
          timestamp: date,
          icon: Icons.assignment,
          color: Colors.orange,
        ));
      }
    }

    // 3. Process recent transactions
    for (var doc in _recentTxDocs) {
      final data = doc.data() as Map<String, dynamic>? ?? {};
      DateTime? date;
      final rawDate = data['createdAt'];
      if (rawDate is Timestamp) {
        date = rawDate.toDate();
      } else if (rawDate is String) {
        date = DateTime.tryParse(rawDate);
      }
      if (date != null) {
        final double amount = (data['amount'] ?? 0.0).toDouble();
        temp.add(AdminActivity(
          title: 'Transaction: ${data['type']} of TSh ${NumberFormat('#,###').format(amount.abs())}',
          timestamp: date,
          icon: Icons.monetization_on,
          color: Colors.green,
        ));
      }
    }

    // Sort combined activities by timestamp descending
    temp.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    setState(() {
      _activities = temp.take(5).toList();
    });
  }

  void _cancelSubscriptions() {
    _usersSubscription?.cancel();
    _techsSubscription?.cancel();
    _bookingsSubscription?.cancel();
    _txSubscription?.cancel();
  }

  @override
  void dispose() {
    _cancelSubscriptions();
    super.dispose();
  }

  Future<void> _refreshData() async {
    _cancelSubscriptions();
    _subscribeToStreams();
  }

  String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _showReportsDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      debugPrint("REPORTS DEBUG: Auth User ID = ${currentUser?.uid}, Email = ${currentUser?.email}");
      if (currentUser != null) {
        final doc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
        debugPrint("REPORTS DEBUG: Doc exists = ${doc.exists}, Role = ${doc.data()?['role']}, Full Data = ${doc.data()}");
      }
      final usersSnapshot = await FirebaseFirestore.instance.collection('users').get();
      final bookingsSnapshot = await FirebaseFirestore.instance.collection('bookings').get();
      final txSnapshot = await FirebaseFirestore.instance.collection('transactions').get();

      int clients = 0;
      int techs = 0;
      int admins = 0;
      for (var doc in usersSnapshot.docs) {
        final role = doc.data()['role'] ?? 'client';
        if (role == 'client') {
          clients++;
        } else if (role == 'technician') {
          techs++;
        } else if (role == 'admin') {
          admins++;
        }
      }

      int pendingB = 0;
      int acceptedB = 0;
      int completedB = 0;
      int cancelledB = 0;
      for (var doc in bookingsSnapshot.docs) {
        final status = doc.data()['status'] ?? 'pending';
        if (status == 'pending') {
          pendingB++;
        } else if (status == 'accepted') {
          acceptedB++;
        } else if (status == 'completed') {
          completedB++;
        } else if (status == 'cancelled') {
          cancelledB++;
        }
      }

      double totalDeposits = 0;
      double totalWithdrawals = 0;
      for (var doc in txSnapshot.docs) {
        final data = doc.data();
        final type = data['type'] ?? '';
        final amount = (data['amount'] ?? 0.0).toDouble();
        if (type == 'deposit') {
          totalDeposits += amount;
        } else if (type == 'withdrawal') {
          totalWithdrawals += amount;
        }
      }

      if (context.mounted) {
        Navigator.pop(context); // Dismiss loading
        
        final currency = NumberFormat.currency(symbol: 'TSh ', decimalDigits: 0);

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.bar_chart, color: AppColors.primaryBlue),
                SizedBox(width: 8),
                Text('System Reports Summary'),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('User Accounts', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(),
                  Text('Clients: $clients'),
                  Text('Technicians: $techs'),
                  Text('Admins: $admins'),
                  const SizedBox(height: 16),
                  
                  const Text('Service Bookings', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(),
                  Text('Pending Request: $pendingB'),
                  Text('Accepted Jobs: $acceptedB'),
                  Text('Completed Jobs: $completedB'),
                  Text('Cancelled Jobs: $cancelledB'),
                  const SizedBox(height: 16),
                  
                  const Text('Transaction Volume', style: TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(),
                  Text('Deposits: ${currency.format(totalDeposits)}'),
                  Text('Payouts (Withdrawals): ${currency.format(totalWithdrawals.abs())}'),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading reports: $e')));
      }
    }
  }

  void _showSettingsDialog(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    double commission = 15.0;
    double minWithdrawal = 10000.0;
    String supportEmail = 'support@fundiconnect.com';

    try {
      final doc = await FirebaseFirestore.instance.collection('settings').doc('system').get();
      if (doc.exists) {
        final data = doc.data()!;
        commission = (data['commission_rate'] ?? 15.0).toDouble();
        minWithdrawal = (data['min_withdrawal'] ?? 10000.0).toDouble();
        supportEmail = data['support_email'] ?? 'support@fundiconnect.com';
      } else {
        await FirebaseFirestore.instance.collection('settings').doc('system').set({
          'commission_rate': 15.0,
          'min_withdrawal': 10000.0,
          'support_email': 'support@fundiconnect.com',
        });
      }
    } catch (e) {
      debugPrint("Settings load error: $e");
    }

    if (context.mounted) {
      Navigator.pop(context); // Dismiss loading

      final commController = TextEditingController(text: commission.toString());
      final minController = TextEditingController(text: minWithdrawal.toString());
      final emailController = TextEditingController(text: supportEmail);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.settings, color: AppColors.primaryBlue),
              SizedBox(width: 8),
              Text('System Settings'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: commController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Commission Fee (%)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: minController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Minimum Payout (TSh)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Support Contact Email'),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context); // Dismiss settings dialog
                    _showCreateAdminDialog(context);
                  },
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add New Admin'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 40),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                final comm = double.tryParse(commController.text);
                final minW = double.tryParse(minController.text);
                final email = emailController.text.trim();

                if (comm == null || minW == null || email.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid settings')));
                  return;
                }

                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(child: CircularProgressIndicator()),
                );

                try {
                  await FirebaseFirestore.instance.collection('settings').doc('system').set({
                    'commission_rate': comm,
                    'min_withdrawal': minW,
                    'support_email': email,
                  });
                  if (context.mounted) {
                    Navigator.pop(context); // Dismiss saving loader
                    Navigator.pop(context); // Dismiss dialog
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Settings saved successfully!'), backgroundColor: Colors.green),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(context); // Dismiss saving loader
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error saving: $e'), backgroundColor: Colors.red));
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      );
    }
  }

  void _showCreateAdminDialog(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.admin_panel_settings, color: AppColors.primaryBlue),
                SizedBox(width: 8),
                Text('Add New Admin'),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter full name' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Enter email';
                          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(val.trim())) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          prefixIcon: Icon(Icons.phone),
                        ),
                        validator: (val) => val == null || val.trim().isEmpty ? 'Enter phone number' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Enter password';
                          if (val.length < 6) return 'Password must be at least 6 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (val) {
                          if (val != passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    final name = nameController.text.trim();
                    final email = emailController.text.trim();
                    final phone = phoneController.text.trim();
                    final password = passwordController.text;

                    Navigator.pop(context); // Close input dialog
                    _createAdminAccount(
                      name: name,
                      email: email,
                      phone: phone,
                      password: password,
                      context: context,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Create'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _createAdminAccount({
    required String name,
    required String email,
    required String phone,
    required String password,
    required BuildContext context,
  }) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    FirebaseApp? tempApp;
    try {
      final FirebaseApp defaultApp = Firebase.app();
      final FirebaseOptions options = defaultApp.options;

      // Reuse existing temp app or initialize once
      try {
        tempApp = Firebase.app('temp_admin_app');
      } catch (_) {
        tempApp = await Firebase.initializeApp(
          name: 'temp_admin_app',
          options: options,
        );
      }

      final FirebaseAuth tempAuth = FirebaseAuth.instanceFor(app: tempApp);

      // Create the user on the secondary app so the current admin stays signed in
      final UserCredential userCredential = await tempAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final String uid = userCredential.user!.uid;

      // Run the Firestore write and the temporary sign-out in parallel
      // to reduce network latency and make the process faster.
      await Future.wait([
        tempAuth.signOut(),
        FirebaseFirestore.instance.collection('users').doc(uid).set({
          'user_id': uid,
          'uid': uid,
          'full_name': name,
          'email': email,
          'phone': phone,
          'role': 'admin',
          'status': 'active',
          'created_at': DateTime.now().toIso8601String(),
        }),
      ]);

      if (context.mounted) {
        Navigator.pop(context); // Dismiss loading dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Admin Created'),
              ],
            ),
            content: Text('Admin account for "$name" has been created successfully.\n\nThey can now log in with:\n📧 $email'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.pop(context); // Dismiss loading dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.error, color: Colors.red),
                SizedBox(width: 8),
                Text('Error'),
              ],
            ),
            content: Text('Failed to create admin account:\n${e.toString()}'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Active SOS Alerts Stream
            StreamBuilder<QuerySnapshot>(
              stream: Provider.of<SosProvider>(context, listen: false).getActiveSOSAlerts(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                  return Column(
                    children: snapshot.data!.docs.map((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.red, width: 2),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 40),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('ACTIVE SOS ALERT', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16)),
                                  Text('User: ${data['user_name']} (${data['role']})'),
                                  Text('Phone: ${data['phone']}'),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Provider.of<SosProvider>(context, listen: false).resolveSOS(doc.id);
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                              child: const Text('Resolve'),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            
            // Stats Row
            _isLoading
                ? const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 20), child: CircularProgressIndicator()))
                : Row(
                    children: [
                      Expanded(child: _buildStatCard('Total Users', '$_totalUsers', Icons.people, Colors.blue)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStatCard('Technicians', '$_totalTechnicians', Icons.build, Colors.green)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildStatCard('Pending', '$_pendingTechnicians', Icons.pending, Colors.orange)),
                    ],
                  ),
            const SizedBox(height: 24),
            // Quick Actions
            const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildActionCard('Verify Technicians', Icons.verified, Colors.green, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PendingTechniciansScreen()));
                }),
                _buildActionCard('View All Users', Icons.people, Colors.blue, () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const AllUsersScreen()));
                }),
                _buildActionCard('View Reports', Icons.bar_chart, Colors.purple, () => _showReportsDialog(context)),
                _buildActionCard('Settings', Icons.settings, Colors.grey, () => _showSettingsDialog(context)),
              ],
            ),
            const SizedBox(height: 24),
            // Recent Activity
            const Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _isLoading
                ? const Center(child: Padding(padding: EdgeInsets.symmetric(vertical: 20), child: CircularProgressIndicator()))
                : _activities.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(child: Text('No recent activity found', style: TextStyle(color: Colors.grey))),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _activities.length,
                        itemBuilder: (context, index) {
                          final act = _activities[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              radius: 16,
                              backgroundColor: act.color.withOpacity(0.1),
                              child: Icon(act.icon, size: 16, color: act.color),
                            ),
                            title: Text(act.title, style: const TextStyle(fontSize: 14)),
                            subtitle: Text(_formatTimeAgo(act.timestamp), style: const TextStyle(fontSize: 11, color: AppColors.grayText)),
                          );
                        },
                      ),
          ],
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
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: const TextStyle(fontSize: 11, color: AppColors.grayText)),
        ],
      ),
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}