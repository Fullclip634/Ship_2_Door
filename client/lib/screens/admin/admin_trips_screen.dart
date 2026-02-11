import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';
import '../../widgets/common_widgets.dart';

class AdminTripsScreen extends StatefulWidget {
  const AdminTripsScreen({super.key});

  @override
  State<AdminTripsScreen> createState() => _AdminTripsScreenState();
}

class _AdminTripsScreenState extends State<AdminTripsScreen> {
  final ApiService _api = ApiService();
  List<dynamic> _trips = [];
  bool _isLoading = true;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() => _isLoading = true);
    try {
      final status = _filter == 'all' ? null : _filter;
      final response = await _api.getTrips(status: status);
      setState(() {
        _trips = response.data['trips'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showCreateTripDialog() {
    final originCtrl = TextEditingController(text: 'Manila');
    final destCtrl = TextEditingController(text: 'Bohol');
    final departureDateCtrl = TextEditingController();
    final arrivalDateCtrl = TextEditingController();
    final capacityCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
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
                'Create New Trip',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: originCtrl,
                decoration: const InputDecoration(
                  hintText: 'Origin',
                  prefixIcon: Icon(Icons.flight_takeoff_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: destCtrl,
                decoration: const InputDecoration(
                  hintText: 'Destination',
                  prefixIcon: Icon(Icons.flight_land_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: departureDateCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                  hintText: 'Departure date',
                  prefixIcon: Icon(Icons.calendar_today_rounded, size: 20),
                ),
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now().add(const Duration(days: 1)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 120)),
                  );
                  if (d != null) {
                    departureDateCtrl.text =
                        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: arrivalDateCtrl,
                readOnly: true,
                decoration: const InputDecoration(
                  hintText: 'Estimated arrival date',
                  prefixIcon: Icon(Icons.event_rounded, size: 20),
                ),
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now().add(const Duration(days: 3)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 120)),
                  );
                  if (d != null) {
                    arrivalDateCtrl.text =
                        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: capacityCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Max capacity (items)',
                  prefixIcon: Icon(Icons.inventory_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Notes (optional)',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 24),
                    child: Icon(Icons.notes_rounded, size: 20),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    if (originCtrl.text.isEmpty ||
                        destCtrl.text.isEmpty ||
                        departureDateCtrl.text.isEmpty) {
                      Helpers.showSnackBar(
                        ctx,
                        'Please fill required fields',
                        isError: true,
                      );
                      return;
                    }
                    try {
                      await _api.createTrip({
                        'origin': originCtrl.text.trim(),
                        'destination': destCtrl.text.trim(),
                        'departure_date': departureDateCtrl.text,
                        'estimated_arrival': arrivalDateCtrl.text.isEmpty
                            ? null
                            : arrivalDateCtrl.text,
                        'max_capacity': int.tryParse(capacityCtrl.text),
                        'notes': notesCtrl.text.trim(),
                      });
                      if (ctx.mounted) Navigator.pop(ctx);
                      Helpers.showSnackBar(
                        context,
                        'Trip created successfully!',
                      );
                      _loadTrips();
                    } catch (e) {
                      if (ctx.mounted) {
                        Helpers.showSnackBar(
                          ctx,
                          'Failed to create trip',
                          isError: true,
                        );
                      }
                    }
                  },
                  child: const Text('Create Trip'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUpdateStatusDialog(Map<String, dynamic> trip) {
    final statuses = [
      'upcoming',
      'departed',
      'in_transit',
      'arrived',
      'completed',
      'cancelled',
    ];
    String selected = trip['status'] ?? 'upcoming';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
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
                'Update Trip Status',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${trip['origin']} → ${trip['destination']}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: statuses.map((s) {
                  final isSelected = selected == s;
                  final color = Helpers.getStatusColor(s);
                  return GestureDetector(
                    onTap: () => setSheetState(() => selected = s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? color.withValues(alpha: 0.15)
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                        border: isSelected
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
                          const SizedBox(width: 6),
                          Text(
                            AppConstants.tripStatusLabels[s] ?? s,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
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
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await _api.updateTripStatus(trip['id'], selected);
                      if (ctx.mounted) Navigator.pop(ctx);
                      Helpers.showSnackBar(context, 'Status updated!');
                      _loadTrips();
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
                  child: const Text('Update Status'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBroadcastDialog(Map<String, dynamic> trip) {
    final messageCtrl = TextEditingController();
    String updateType = 'general';
    final types = [
      'departure',
      'in_transit',
      'delay',
      'arrival',
      'weather',
      'general',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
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
                'Broadcast Update',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Notify all customers with bookings on this trip',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: types.map((t) {
                  final isSelected = updateType == t;
                  return GestureDetector(
                    onTap: () => setSheetState(() => updateType = t),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.12)
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                        border: isSelected
                            ? Border.all(color: AppColors.primary)
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Helpers.getTripUpdateIcon(t),
                            size: 16,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textLight,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            t.replaceAll('_', ' ').toUpperCase(),
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: messageCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Type your update message...',
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 48),
                    child: Icon(Icons.message_rounded, size: 20),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (messageCtrl.text.trim().isEmpty) {
                      Helpers.showSnackBar(
                        ctx,
                        'Please enter a message',
                        isError: true,
                      );
                      return;
                    }
                    try {
                      await _api.postTripUpdate(
                        trip['id'],
                        messageCtrl.text.trim(),
                        updateType,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      Helpers.showSnackBar(
                        context,
                        'Update broadcast to customers!',
                      );
                    } catch (e) {
                      if (ctx.mounted) {
                        Helpers.showSnackBar(
                          ctx,
                          'Failed to broadcast',
                          isError: true,
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.campaign_rounded, size: 20),
                  label: const Text('Broadcast'),
                ),
              ),
            ],
          ),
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
          'Trip Management',
          style: GoogleFonts.inter(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateTripDialog,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'New Trip',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          // Filters
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final f in [
                  'all',
                  'upcoming',
                  'departed',
                  'in_transit',
                  'arrived',
                  'completed',
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: _filter == f,
                      label: Text(
                        f == 'all'
                            ? 'All'
                            : (AppConstants.tripStatusLabels[f] ?? f),
                      ),
                      onSelected: (_) {
                        setState(() => _filter = f);
                        _loadTrips();
                      },
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primary,
                      labelStyle: GoogleFonts.inter(
                        fontWeight: _filter == f
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: _filter == f
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: _isLoading
                ? const LoadingWidget()
                : _trips.isEmpty
                ? const EmptyState(
                    icon: Icons.directions_boat_outlined,
                    title: 'No trips',
                    subtitle: 'Create your first trip to get started',
                  )
                : RefreshIndicator(
                    onRefresh: _loadTrips,
                    color: AppColors.primary,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: _trips.length,
                      itemBuilder: (context, index) {
                        final trip = _trips[index];
                        return _buildTripCard(trip);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripCard(Map<String, dynamic> trip) {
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
                          Text(
                            '${Helpers.formatDate(trip['departure_date'])} — ${Helpers.formatDate(trip['estimated_arrival'])}',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(status: trip['status'] ?? 'upcoming'),
                  ],
                ),
                if (trip['max_capacity'] != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.inventory_rounded,
                        size: 16,
                        color: AppColors.textLight,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Capacity: ${trip['current_bookings'] ?? 0} / ${trip['max_capacity']}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Action buttons
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _showUpdateStatusDialog(trip),
                    icon: const Icon(Icons.sync_rounded, size: 18),
                    label: Text(
                      'Status',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                Container(width: 1, height: 24, color: AppColors.border),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _showBroadcastDialog(trip),
                    icon: const Icon(Icons.campaign_rounded, size: 18),
                    label: Text(
                      'Broadcast',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
