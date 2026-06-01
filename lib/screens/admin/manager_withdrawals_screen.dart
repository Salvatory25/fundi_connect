import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/wallet_provider.dart';
import '../../models/wallet_transaction.dart';
import 'package:intl/intl.dart';

class ManagerWithdrawalsScreen extends StatefulWidget {
  const ManagerWithdrawalsScreen({super.key});

  @override
  State<ManagerWithdrawalsScreen> createState() => _ManagerWithdrawalsScreenState();
}

class _ManagerWithdrawalsScreenState extends State<ManagerWithdrawalsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WalletProvider>(context, listen: false).fetchWithdrawals();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: 'TSh ', decimalDigits: 0);

    return Scaffold(
      body: Consumer<WalletProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final withdrawals = provider.transactions.where((tx) => tx.type == 'withdrawal').toList();

          if (withdrawals.isEmpty) {
            return const Center(child: Text('No pending withdrawals found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: withdrawals.length,
            itemBuilder: (context, index) {
              final tx = withdrawals[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.orangeAccent,
                    child: Icon(Icons.outbox, color: Colors.white),
                  ),
                  title: FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance.collection('users').doc(tx.userId).get(),
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data!.exists) {
                        final data = snapshot.data!.data() as Map<String, dynamic>;
                        return Text(
                          data['full_name'] ?? 'Unknown User',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        );
                      }
                      return Text('Technician: ${tx.userId.substring(0, 5)}...');
                    },
                  ),
                  subtitle: Text('Ref: ${tx.reference}\n${DateFormat('MMM dd, HH:mm').format(tx.createdAt)}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        currencyFormat.format(tx.amount.abs()),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                      Text(
                        tx.status.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          color: tx.status == 'pending' 
                              ? Colors.orange 
                              : (tx.status == 'completed' ? Colors.green : Colors.red),
                        ),
                      ),
                    ],
                  ),
                  onTap: () => _showWithdrawalActionDialog(context, tx),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showWithdrawalActionDialog(BuildContext context, WalletTransaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Process Withdrawal'),
        content: Text('Approve or Reject withdrawal of TSh ${transaction.amount.abs()} for User ${transaction.userId}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final walletProvider = Provider.of<WalletProvider>(context, listen: false);
              final success = await walletProvider.updateTransactionStatus(transaction.id, 'failed');
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Withdrawal rejected successfully' : 'Failed to reject withdrawal'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Reject', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () async {
              final walletProvider = Provider.of<WalletProvider>(context, listen: false);
              final success = await walletProvider.updateTransactionStatus(transaction.id, 'completed');
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Withdrawal approved successfully' : 'Failed to approve withdrawal'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Approve', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
