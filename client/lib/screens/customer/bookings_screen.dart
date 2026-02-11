import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';
import 'book_shipment_screen.dart';

class CustomerBookingsScreen extends StatefulWidget {
  const CustomerBookingsScreen({super.key});

  @override
  State<CustomerBookingsScreen> createState() => _CustomerBookingsScreenState();
}

class _CustomerBookingsScreenState extends State<CustomerBookingsScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _bookings = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';

  final _filters = ['all', 'pending', 'in_transit', 'delivered'];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _isLoading = true);
    try {
      final status = _selectedFilter == 'all' ? null : _selectedFilter;
      final response = await _api.getBookings(deliveryStatus: status);
      setState(() {
        _bookings = response.data['bookings'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'My Bookings',
          style: GoogleFonts.inter(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BookShipmentScreen()),
                ).then((_) => _loadBookings());
              },
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Book'),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(
                      filter == 'all'
                          ? 'All'
                          : (AppConstants.deliveryStatusLabels[filter] ??
                                filter),
                    ),
                    onSelected: (_) {
                      setState(() => _selectedFilter = filter);
                      _loadBookings();
                    },
                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                    checkmarkColor: AppColors.primary,
                    labelStyle: GoogleFonts.inter(
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: _isLoading
                ? const LoadingWidget()
                : _bookings.isEmpty
                ? EmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: 'No bookings yet',
                    subtitle: 'Book your first shipment to get started',
                    action: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BookShipmentScreen(),
                          ),
                        ).then((_) => _loadBookings());
                      },
                      icon: const Icon(Icons.add_rounded, size: 20),
                      label: const Text('Book a Shipment'),
                    ),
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
    final trip = booking['trip'] as Map<String, dynamic>?;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Helpers.getCategoryIcon(
                      booking['item_category'] ?? 'others',
                    ),
                    color: AppColors.secondary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking['booking_code'] ?? '',
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        booking['item_description'] ?? '',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: booking['delivery_status'] ?? 'pending'),
              ],
            ),

            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 14),

            // Details
            Row(
              children: [
                Expanded(
                  child: _buildDetailItem(
                    Icons.person_outline_rounded,
                    'Recipient',
                    booking['recipient_name'] ?? '',
                  ),
                ),
                Expanded(
                  child: _buildDetailItem(
                    Icons.phone_outlined,
                    'Phone',
                    booking['recipient_phone'] ?? '',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (trip != null)
                  Expanded(
                    child: _buildDetailItem(
                      Icons.directions_boat_outlined,
                      'Route',
                      '${trip['origin']} → ${trip['destination']}',
                    ),
                  ),
                Expanded(
                  child: _buildDetailItem(
                    Icons.payments_outlined,
                    'Price',
                    Helpers.formatCurrency(booking['price']),
                  ),
                ),
              ],
            ),

            // Pickup & Payment badges
            const SizedBox(height: 12),
            Row(
              children: [
                StatusBadge(
                  status: booking['pickup_status'] ?? 'pending',
                  label:
                      'Pickup: ${AppConstants.pickupStatusLabels[booking['pickup_status']] ?? 'Pending'}',
                  fontSize: 11,
                ),
                const SizedBox(width: 8),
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

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textLight),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textLight,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ],
    );
  }
}
