import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../utils/helpers.dart';

class BookShipmentScreen extends StatefulWidget {
  final int? tripId;
  const BookShipmentScreen({super.key, this.tripId});

  @override
  State<BookShipmentScreen> createState() => _BookShipmentScreenState();
}

class _BookShipmentScreenState extends State<BookShipmentScreen> {
  final ApiService _api = ApiService();
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;
  bool _isSubmitting = false;

  // Trip selection
  List<dynamic> _availableTrips = [];
  int? _selectedTripId;

  // Item details
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _weightController = TextEditingController();
  final _instructionsController = TextEditingController();
  String _selectedCategory = 'others';

  // Recipient
  final _recipientNameController = TextEditingController();
  final _recipientPhoneController = TextEditingController();
  final _recipientAddressController = TextEditingController();

  // Pickup
  final _pickupAddressController = TextEditingController();
  final _pickupDateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedTripId = widget.tripId;
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    try {
      final response = await _api.getTrips(status: 'upcoming');
      setState(() {
        _availableTrips = response.data['trips'] ?? [];
      });
    } catch (e) {
      // handle error
    }
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTripId == null) {
      Helpers.showSnackBar(context, 'Please select a trip', isError: true);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _api.createBooking({
        'trip_id': _selectedTripId,
        'item_description': _descriptionController.text.trim(),
        'item_quantity': int.tryParse(_quantityController.text) ?? 1,
        'item_weight_kg': double.tryParse(_weightController.text),
        'item_category': _selectedCategory,
        'special_instructions': _instructionsController.text.trim(),
        'recipient_name': _recipientNameController.text.trim(),
        'recipient_phone': _recipientPhoneController.text.trim(),
        'recipient_address': _recipientAddressController.text.trim(),
        'pickup_address': _pickupAddressController.text.trim(),
        'pickup_date': _pickupDateController.text.trim(),
      });

      if (mounted) {
        Helpers.showSnackBar(context, 'Booking created successfully!');
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        Helpers.showSnackBar(
          context,
          'Failed to create booking',
          isError: true,
        );
      }
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _quantityController.dispose();
    _weightController.dispose();
    _instructionsController.dispose();
    _recipientNameController.dispose();
    _recipientPhoneController.dispose();
    _recipientAddressController.dispose();
    _pickupAddressController.dispose();
    _pickupDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Book a Shipment',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Step indicator
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: Row(
                children: [
                  _buildStep(0, 'Trip', Icons.directions_boat_rounded),
                  _buildStepLine(0),
                  _buildStep(1, 'Item', Icons.inventory_2_rounded),
                  _buildStepLine(1),
                  _buildStep(2, 'Recipient', Icons.person_rounded),
                  _buildStepLine(2),
                  _buildStep(3, 'Pickup', Icons.location_on_rounded),
                ],
              ),
            ),

            // Step content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: [
                    _buildTripStep(),
                    _buildItemStep(),
                    _buildRecipientStep(),
                    _buildPickupStep(),
                  ][_currentStep],
                ),
              ),
            ),

            // Bottom buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(
                    color: AppColors.border.withValues(alpha: 0.5),
                  ),
                ),
              ),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _currentStep--),
                        child: const Text('Back'),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () {
                              if (_currentStep < 3) {
                                setState(() => _currentStep++);
                              } else {
                                _submitBooking();
                              }
                            },
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _currentStep < 3 ? 'Continue' : 'Submit Booking',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(int step, String label, IconData icon) {
    final isActive = _currentStep >= step;
    final isCurrent = _currentStep == step;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.surfaceVariant,
            shape: BoxShape.circle,
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            icon,
            size: 20,
            color: isActive ? Colors.white : AppColors.textLight,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            color: isActive ? AppColors.primary : AppColors.textLight,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int step) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 18),
        color: _currentStep > step ? AppColors.primary : AppColors.border,
      ),
    );
  }

  Widget _buildTripStep() {
    return Column(
      key: const ValueKey('trip'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select a Trip',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Choose an upcoming trip for your shipment',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        ..._availableTrips.map((trip) {
          final isSelected = _selectedTripId == trip['id'];
          return GestureDetector(
            onTap: () => setState(() => _selectedTripId = trip['id']),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withValues(alpha: 0.05)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.directions_boat_rounded,
                    color: isSelected ? AppColors.primary : AppColors.textLight,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${trip['origin']} → ${trip['destination']}',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          Helpers.formatDate(trip['departure_date']),
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                      size: 24,
                    ),
                ],
              ),
            ),
          );
        }),
        if (_availableTrips.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.warningLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.warning,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No upcoming trips available. Please check back later.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildItemStep() {
    return Column(
      key: const ValueKey('item'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Item Details',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Describe what you\'re shipping',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _descriptionController,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Item description',
            prefixIcon: Icon(Icons.description_outlined, size: 20),
          ),
          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 14),

        // Category dropdown
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          decoration: const InputDecoration(
            hintText: 'Category',
            prefixIcon: Icon(Icons.category_outlined, size: 20),
          ),
          items: AppConstants.itemCategories.entries
              .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
              .toList(),
          onChanged: (v) => setState(() => _selectedCategory = v ?? 'others'),
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Qty',
                  prefixIcon: Icon(Icons.numbers_rounded, size: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Weight (kg)',
                  prefixIcon: Icon(Icons.scale_rounded, size: 20),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        TextFormField(
          controller: _instructionsController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText:
                'Special instructions (optional)\ne.g. Handle with care, fragile...',
            prefixIcon: Padding(
              padding: EdgeInsets.only(bottom: 40),
              child: Icon(Icons.notes_rounded, size: 20),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecipientStep() {
    return Column(
      key: const ValueKey('recipient'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recipient Details',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Who will receive the shipment?',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _recipientNameController,
          decoration: const InputDecoration(
            hintText: 'Recipient name',
            prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
          ),
          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _recipientPhoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            hintText: 'Phone number',
            prefixIcon: Icon(Icons.phone_outlined, size: 20),
          ),
          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _recipientAddressController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText:
                'Delivery address\ne.g. Purok 1, Brgy. San Jose, Tagbilaran City',
            prefixIcon: Padding(
              padding: EdgeInsets.only(bottom: 40),
              child: Icon(Icons.location_on_outlined, size: 20),
            ),
          ),
          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
        ),
      ],
    );
  }

  Widget _buildPickupStep() {
    return Column(
      key: const ValueKey('pickup'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pickup Details',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Where should we pick up the item?',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: _pickupAddressController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Pickup address',
            prefixIcon: Padding(
              padding: EdgeInsets.only(bottom: 40),
              child: Icon(Icons.home_outlined, size: 20),
            ),
          ),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _pickupDateController,
          readOnly: true,
          decoration: const InputDecoration(
            hintText: 'Preferred pickup date',
            prefixIcon: Icon(Icons.calendar_today_rounded, size: 20),
          ),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now().add(const Duration(days: 1)),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 60)),
            );
            if (date != null) {
              setState(() {
                _pickupDateController.text =
                    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
              });
            }
          },
        ),
        const SizedBox(height: 24),

        // Summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Booking Summary',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _buildSummaryRow('Item', _descriptionController.text),
              _buildSummaryRow(
                'Category',
                AppConstants.itemCategories[_selectedCategory] ??
                    _selectedCategory,
              ),
              _buildSummaryRow('Qty', _quantityController.text),
              _buildSummaryRow('Recipient', _recipientNameController.text),
              _buildSummaryRow('Delivery to', _recipientAddressController.text),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
