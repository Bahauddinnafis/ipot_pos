import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/order_entities.dart';
import '../cubits/order_cubit.dart';

class OrderConfirmationPage extends StatefulWidget {
  const OrderConfirmationPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderConfirmationPage> createState() => _OrderConfirmationPageState();
}

class _OrderConfirmationPageState extends State<OrderConfirmationPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderCubit>().startPolling(widget.orderId);
      context.read<OrderCubit>().refreshStatus(widget.orderId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<OrderCubit, OrderState>(
          builder: (context, state) {
            final snapshot = state.statusSnapshot;
            final currentStatus = snapshot?.status ?? OrderStatus.pending;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Your order has been placed successfully.',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text('Order ID: ${widget.orderId}'),
                        if (snapshot?.estimatedMinutes != null) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            'Estimated prep time: ${snapshot!.estimatedMinutes} min',
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Order tracking',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                for (final step in OrderStatus.values)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      _iconFor(step, currentStatus),
                      color: _colorFor(step, currentStatus),
                    ),
                    title: Text(step.label),
                    subtitle: Text(_subtitleFor(step, currentStatus)),
                  ),
                const Spacer(),
                FilledButton.tonal(
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                  child: const Text('Back to QR scanner'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  IconData _iconFor(OrderStatus step, OrderStatus current) {
    if (step.index < current.index) {
      return Icons.check_circle;
    }
    if (step == current) {
      return Icons.radio_button_checked;
    }
    return Icons.radio_button_unchecked;
  }

  Color _colorFor(OrderStatus step, OrderStatus current) {
    if (step.index < current.index) {
      return Colors.green;
    }
    if (step == current) {
      return Theme.of(context).colorScheme.primary;
    }
    return Colors.black38;
  }

  String _subtitleFor(OrderStatus step, OrderStatus current) {
    if (step.index < current.index) {
      return 'Done';
    }
    if (step == current) {
      return 'Current step';
    }
    return 'Waiting';
  }
}