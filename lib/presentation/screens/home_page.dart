import 'package:flutter/material.dart';
import 'package:water_bill_manager/core/constants/app_colors.dart';
import 'package:water_bill_manager/presentation/screens/new_bill_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 20, 5, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Welcome Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back!',
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Abraham Lincoln',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 8),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// Quick Actions title
              Text(
                'Quick Actions',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildQuickActionCard(
                      icon: Icons.water_drop_outlined,
                      label: 'New Bill',
                      color: theme.colorScheme.primary,
                      // in _buildQuickActionCard for 'New Bill'
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NewBillPage()),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _buildQuickActionCard(
                      icon: Icons.history,
                      label: 'History',
                      color: AppColors.success,
                      onTap: () {},
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _buildQuickActionCard(
                      icon: Icons.payment,
                      label: 'Pay Bill',
                      color: AppColors.warning,
                      onTap: () {},
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _buildQuickActionCard(
                      icon: Icons.help_outline,
                      label: 'Help',
                      color: theme.colorScheme.secondary,
                      onTap: () {},
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              /// Recent Bills title
              Text(
                'Recent Bills',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 12),

              const Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      BillTile(
                        date: 'Jan 2026',
                        amount: 'Rs 45.60',
                        status: 'Paid',
                      ),

                      BillTile(
                        date: 'Dec 2025',
                        amount: 'Rs 38.20',
                        status: 'Paid',
                      ),

                      BillTile(
                        date: 'Nov 2025',
                        amount: 'Rs 52.80',
                        status: 'Pending',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),

              const SizedBox(height: 8),

              Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

class BillTile extends StatelessWidget {
  final String date;
  final String amount;
  final String status;

  const BillTile({
    super.key,
    required this.date,
    required this.amount,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isPaid = status == 'Paid';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPaid ? AppColors.success : AppColors.warning,
          child: Icon(
            isPaid ? Icons.check : Icons.pending,
            color: Colors.white,
            size: 20,
          ),
        ),

        title: Text(date),

        subtitle: Text('Status: $status'),

        trailing: Text(
          amount,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),

        onTap: () {},
      ),
    );
  }
}
