import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';
import '../theme.dart';

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              // Success Icon / Animation Placeholder
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: BreadHubTheme.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    size: 80,
                    color: BreadHubTheme.primaryColor,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Order Placed Successfully!',
                textAlign: TextAlign.center,
                style: textTheme.headlineLarge?.copyWith(
                  color: BreadHubTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your artisan bread order has been sent to Golden Crust Atelier. We will notify you once it\'s ready for pickup or delivery.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: BreadHubTheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              // Estimated delivery notice
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: BreadHubTheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: BreadHubTheme.secondaryColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Estimated Time',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '25 - 35 minutes',
                            style: TextStyle(color: BreadHubTheme.onSurfaceVariant, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                icon: const Icon(Icons.receipt_long),
                label: const Text('View Orders'),
                onPressed: () {
                  context.read<AppState>().setCustomerTabIndex(1);
                  Navigator.popUntil(context, ModalRoute.withName('/customer/explore'));
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
