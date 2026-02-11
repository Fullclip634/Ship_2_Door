import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _bookings = [];
  bool _isLoading = true;
  String _deliveryFilter = 'all';
  String _paymentFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    try {
      final response = await _api.getBookings(
        deliveryStatus: _deliveryFilter == 'all' ? null : _deliveryFilter,
        paymentStatus: _paymentFilter == 'all' ? null : _paymentFilter,
      );
      setState(() {
        _bookings = response.data['bookings'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showBookingActions(Map<String, dynamic> booking) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              booking['booking_code'] ?? '',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              booking['item_description'] ?? '',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            // Delivery status update
            Text(
              'Update Delivery Status',
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  [
                    'pending',
                    'in_transit',
                    'out_for_delivery',
                    'delivered',
                    'failed',
                  ].map((s) {
                    final color = Helpers.getStatusColor(s);
                    final isCurrent = booking['delivery_status'] == s;
                    return GestureDetector(
                      onTap: isCurrent
                          ? null
                          : () async {
                              try {
                                await _api.updateDeliveryStatus(
                                  booking['id'],
                                  s,
                                );
                                if (ctx.mounted) Navigator.pop(ctx);
                                Helpers.showSnackBar(
                                  context,
                                  'Delivery status updated!',
                                );
                                _loadBookings();
                              } catch (e) {
                                if (ctx.mounted) {
                                  Helpers.showSnackBar(
                                    ctx,
                                    'Update failed',
                                    isError: true,
                                  );
                                }
                              }
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isCurrent
                              ? color.withValues(alpha: 0.15)
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(10),
                          border: isCurrent
                              ? Border.all(color: color, width: 1.5)
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Helpers.getStatusIcon(s),
                              size: 16,
                              color: color,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              AppConstants.deliveryStatusLabels[s] ?? s,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isCurrent
                                    ? color
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
            ),

            const SizedBox(height: 20),

            // Payment toggle
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        final newStatus = booking['payment_status'] == 'paid'
                            ? 'unpaid'
                            : 'paid';
                        await _api.updatePayment(booking['id'], {
                          'payment_status': newStatus,
                          if (newStatus == 'paid')
                            'price': booking['price'] ?? 0,
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        Helpers.showSnackBar(
                          context,
                          'Payment marked as $newStatus',
                        );
                        _loadBookings();
                      } catch (e) {
                        if (ctx.mounted) {
                          Helpers.showSnackBar(
                            ctx,
                            'Update failed',
                            isError: true,
                          );
                        }
                      }
                    },
                    icon: Icon(
                      booking['payment_status'] == 'paid'
                          ? Icons.money_off_rounded
                          : Icons.payments_rounded,
                      size: 20,
                    ),
                    label: Text(
                      booking['payment_status'] == 'paid'
                          ? 'Mark Unpaid'
                          : 'Mark as Paid',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        final newStatus =
                            booking['pickup_status'] == 'picked_up'
                            ? 'pending'
                            : 'picked_up';
                        await _api.updatePickupStatus(booking['id'], {
                          'pickup_status': newStatus,
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        Helpers.showSnackBar(context, 'Pickup status updated');
                        _loadBookings();
                      } catch (e) {
                        if (ctx.mounted) {
                          Helpers.showSnackBar(
                            ctx,
                            'Update failed',
                            isError: true,
                          );
                        }
                      }
                    },
                    icon: Icon(
                      booking['pickup_status'] == 'picked_up'
                          ? Icons.undo_rounded
                          : Icons.inventory_2_rounded,
                      size: 20,
                    ),
                    label: Text(
                      booking['pickup_status'] == 'picked_up'
                          ? 'Undo Pickup'
                          : 'Mark Picked Up',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'All Bookings',
          style: GoogleFonts.inter(fontWeight: FontWeight.w800),
        ),
      ),
      body: Column(
        children: [
          // Delivery filter row
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final f in [
                  'all',
                  'pending',
                  'in_transit',
                  'out_for_delivery',
                  'delivered',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: _deliveryFilter == f,
                      label: Text(
                        f == 'all'
                            ? 'All'
                            : (AppConstants.deliveryStatusLabels[f] ?? f),
                        style: GoogleFonts.inter(fontSize: 12),
                      ),
                      onSelected: (_) {
                        setState(() => _deliveryFilter = f);
                        _loadBookings();
                      },
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primary,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),

          // Payment filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                for (final f in ['all', 'paid', 'unpaid'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _paymentFilter == f,
                      label: Text(
                        f == 'all' ? 'All Payments' : f.toUpperCase(),
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onSelected: (_) {
                        setState(() => _paymentFilter = f);
                        _loadBookings();
                      },
                      selectedColor: AppColors.success.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.success,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          Expanded(
            child: _isLoading
                ? const LoadingWidget()
                : _bookings.isEmpty
                ? const EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'No bookings found',
                  )
                : RefreshIndicator(
                    onRefresh: _loadBookings,
                    color: AppColors.primary,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _bookings.length,
                      itemBuilder: (context, index) =>
                          _buildBookingCard(_bookings[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final user = booking['user'] as Map<String, dynamic>?;
    final trip = booking['trip'] as Map<String, dynamic>?;

    return GestureDetector(
      onTap: () => _showBookingActions(booking),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Helpers.getCategoryIcon(
                      booking['item_category'] ?? 'others',
                    ),
                    color: AppColors.secondary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking['booking_code'] ?? '',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        booking['item_description'] ?? '',
                        style: GoogleFonts.inter(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Text(
                  Helpers.formatCurrency(booking['price']),
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Customer & trip info
            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 14,
                  color: AppColors.textLight,
                ),
                const SizedBox(width: 4),
                Text(
                  user?['full_name'] ?? 'Customer',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 16),
                if (trip != null) ...[
                  Icon(
                    Icons.directions_boat_outlined,
                    size: 14,
                    color: AppColors.textLight,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${trip['origin']} → ${trip['destination']}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 8),

            // Status badges
            Row(
              children: [
                StatusBadge(
                  status: booking['delivery_status'] ?? 'pending',
                  fontSize: 11,
                ),
                const SizedBox(width: 6),
                StatusBadge(
                  status: booking['pickup_status'] ?? 'pending',
                  label:
                      'Pickup: ${AppConstants.pickupStatusLabels[booking['pickup_status']] ?? 'Pending'}',
                  fontSize: 11,
                ),
                const SizedBox(width: 6),
                StatusBadge(
                  status: booking['payment_status'] == 'paid'
                      ? 'paid'
                      : 'unpaid',
                  label: booking['payment_status'] == 'paid'
                      ? 'Paid'
                      : 'Unpaid',
                  fontSize: 11,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
