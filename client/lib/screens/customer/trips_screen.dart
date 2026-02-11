import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';

class CustomerTripsScreen extends StatefulWidget {
  const CustomerTripsScreen({super.key});

  @override
  State<CustomerTripsScreen> createState() => _CustomerTripsScreenState();
}

class _CustomerTripsScreenState extends State<CustomerTripsScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _trips = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';

  final _filters = ['all', 'upcoming', 'in_transit', 'arrived', 'completed'];

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() => _isLoading = true);
    try {
      final status = _selectedFilter == 'all' ? null : _selectedFilter;
      final response = await _api.getTrips(status: status);
      setState(() {
        _trips = response.data['trips'] ?? [];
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
          'Trips',
          style: GoogleFonts.inter(fontWeight: FontWeight.w800),
        ),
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
                          : (AppConstants.tripStatusLabels[filter] ?? filter),
                    ),
                    onSelected: (_) {
                      setState(() => _selectedFilter = filter);
                      _loadTrips();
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

          // Trip list
          Expanded(
            child: _isLoading
                ? const LoadingWidget()
                : _trips.isEmpty
                ? const EmptyState(
                    icon: Icons.sailing_rounded,
                    title: 'No trips found',
                    subtitle: 'Check back later for available trips',
                  )
                : RefreshIndicator(
                    onRefresh: _loadTrips,
                    color: AppColors.primary,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _trips.length,
                      itemBuilder: (context, index) =>
                          _buildTripCard(_trips[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripCard(Map<String, dynamic> trip) {
    final updates = (trip['updates'] as List?)?.take(2).toList() ?? [];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Route header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.directions_boat_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${trip['origin']} → ${trip['destination']}',
                            style: GoogleFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                Helpers.formatDate(trip['departure_date']),
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (trip['estimated_arrival'] != null) ...[
                                Text(
                                  ' — ',
                                  style: GoogleFonts.inter(
                                    color: AppColors.textLight,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  Helpers.formatDate(trip['estimated_arrival']),
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(status: trip['status'] ?? 'upcoming'),
                  ],
                ),

                // Notes
                if (trip['notes'] != null &&
                    trip['notes'].toString().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      trip['notes'],
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],

                // Recent updates
                if (updates.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  ...updates.map(
                    (u) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Helpers.getTripUpdateIcon(
                              u['update_type'] ?? 'general',
                            ),
                            size: 18,
                            color: Helpers.getStatusColor(
                              u['update_type'] ?? 'general',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  u['message'] ?? '',
                                  style: GoogleFonts.inter(fontSize: 13),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  Helpers.timeAgo(u['created_at']),
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Book button
          if (trip['status'] == 'upcoming')
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: TextButton.icon(
                onPressed: () {
                  // Navigate to book shipment
                },
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(
                  'Book a Shipment',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
