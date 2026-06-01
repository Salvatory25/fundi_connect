import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utils/app_colors.dart';
import '../chat_screen.dart';

class AllUsersScreen extends StatefulWidget {
  const AllUsersScreen({super.key});

  @override
  State<AllUsersScreen> createState() => _AllUsersScreenState();
}

class _AllUsersScreenState extends State<AllUsersScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Clients', 'Technicians', 'Admins'];

  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  StreamSubscription<QuerySnapshot>? _usersSubscription;

  @override
  void initState() {
    super.initState();
    _subscribeToUsers();
  }

  void _subscribeToUsers() {
    _usersSubscription = FirebaseFirestore.instance.collection('users').snapshots().listen((snapshot) {
      if (mounted) {
        final users = snapshot.docs.map((doc) {
          final data = doc.data();
          String rawRole = data['role'] ?? 'client';
          String role = 'Client';
          if (rawRole == 'admin') {
            role = 'Admin';
          } else if (rawRole == 'technician') {
            role = 'Technician';
          }
          
          return {
            'id': doc.id,
            'name': data['full_name'] ?? 'N/A',
            'email': data['email'] ?? 'N/A',
            'phone': data['phone'] ?? '',
            'role': role,
            'status': data['status'] ?? 'active',
          };
        }).toList();

        setState(() {
          _users = users;
          _isLoading = false;
        });
      }
    }, onError: (e) {
      debugPrint("Error fetching users: $e");
      if (mounted) {
        setState(() => _isLoading = false);
      }
    });
  }

  Future<void> _refreshUsers() async {
    _usersSubscription?.cancel();
    _subscribeToUsers();
  }

  @override
  void dispose() {
    _usersSubscription?.cancel();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredUsers {
    if (_selectedFilter == 'All') return _users;
    String targetRole = 'Client';
    if (_selectedFilter == 'Clients') targetRole = 'Client';
    if (_selectedFilter == 'Technicians') targetRole = 'Technician';
    if (_selectedFilter == 'Admins') targetRole = 'Admin';
    return _users.where((user) => user['role'] == targetRole).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredUsers;

    return Material(
      color: Colors.transparent,
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Filter Chips row — Material ancestor is now provided above
                Container(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _filters.map((filter) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(filter),
                            selected: _selectedFilter == filter,
                            onSelected: (_) {
                              setState(() => _selectedFilter = filter);
                            },
                            selectedColor: AppColors.primaryBlue.withOpacity(0.2),
                            checkmarkColor: AppColors.primaryBlue,
                            labelStyle: TextStyle(
                              color: _selectedFilter == filter
                                  ? AppColors.primaryBlue
                                  : null,
                              fontWeight: _selectedFilter == filter
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                // Users list — Expanded fills remaining height
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people_outline,
                                  size: 64,
                                  color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text(
                                'No $_selectedFilter found',
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _refreshUsers,
                          child: ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final user = filtered[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                child: ListTile(
                                  onTap: () => _showUserManagementSheet(context, user),
                                  leading: CircleAvatar(
                                    backgroundColor: _getRoleColor(user['role']),
                                    child: Icon(_getRoleIcon(user['role']),
                                        color: Colors.white),
                                  ),
                                  title: Text(user['name'],
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  subtitle: Text(user['email']),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(user['status'])
                                          .withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      user['status'],
                                      style: TextStyle(
                                          color: _getStatusColor(user['status']),
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'Admin': return Colors.red;
      case 'Technician': return Colors.green;
      default: return Colors.blue;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'Admin': return Icons.admin_panel_settings;
      case 'Technician': return Icons.build;
      default: return Icons.person;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'verified': return Colors.green;
      case 'active': return Colors.green;
      case 'pending': return Colors.orange;
      case 'suspended': return Colors.red;
      default: return Colors.blue;
    }
  }

  void _showUserManagementSheet(BuildContext context, Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: _getRoleColor(user['role']).withOpacity(0.1),
                        child: Icon(_getRoleIcon(user['role']), color: _getRoleColor(user['role']), size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user['name'],
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${user['role']} • Status: ${user['status']}',
                              style: TextStyle(color: Colors.grey[600], fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Contact Section
                  const Text('Contact User', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildContactButton(
                        context,
                        icon: Icons.phone,
                        label: 'Call',
                        color: Colors.green,
                        onPressed: () => _launchURL(context, 'tel:${user['phone']}'),
                      ),
                      _buildContactButton(
                        context,
                        icon: Icons.message,
                        label: 'SMS',
                        color: Colors.orange,
                        onPressed: () => _launchURL(context, 'sms:${user['phone']}'),
                      ),
                      _buildContactButton(
                        context,
                        icon: Icons.email,
                        label: 'Email',
                        color: Colors.blue,
                        onPressed: () => _launchURL(context, 'mailto:${user['email']}'),
                      ),
                      _buildContactButton(
                        context,
                        icon: Icons.chat,
                        label: 'Chat',
                        color: AppColors.primaryBlue,
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(
                                receiverId: user['id'],
                                receiverName: user['name'],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Manage Status Section
                  const Text('Manage Account Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatusActionCard(
                          label: 'Activate',
                          color: Colors.green,
                          isActive: user['status'] == 'active' || user['status'] == 'verified',
                          onTap: () => _updateUserStatus(context, user['id'], 'active'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatusActionCard(
                          label: 'Pending',
                          color: Colors.orange,
                          isActive: user['status'] == 'pending',
                          onTap: () => _updateUserStatus(context, user['id'], 'pending'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildStatusActionCard(
                          label: 'Suspend',
                          color: Colors.red,
                          isActive: user['status'] == 'suspended',
                          onTap: () => _updateUserStatus(context, user['id'], 'suspended'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Delete Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.delete_forever, color: Colors.red),
                      label: const Text('Delete User Profile', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _confirmDeleteUser(context, user),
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

  Widget _buildContactButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 70,
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusActionCard({
    required String label,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? color : color.withOpacity(0.05),
          border: Border.all(color: color, width:isActive ? 2 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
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

  Future<void> _updateUserStatus(BuildContext context, String userId, String status) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({'status': status});
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User status updated to $status'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _confirmDeleteUser(BuildContext context, Map<String, dynamic> user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete User Profile?'),
          content: Text('Are you sure you want to delete ${user['name']}? This will permanently delete their profile from Firestore. If they are a technician, their technician registration will also be deleted.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      try {
        final userId = user['id'];
        await FirebaseFirestore.instance.collection('users').doc(userId).delete();
        if (user['role'] == 'Technician') {
          await FirebaseFirestore.instance.collection('technicians').doc(userId).delete();
        }
        if (context.mounted) {
          Navigator.pop(context); // Close bottom sheet
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User profile deleted successfully'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting profile: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }
}