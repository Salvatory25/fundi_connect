import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/technician.dart';
import '../../models/service_request.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../utils/helpers.dart';
import '../../services/location_service.dart';

class BookingScreen extends StatefulWidget {
  final Technician technician;

  const BookingScreen({super.key, required this.technician});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _location = '';
  bool _isLoadingLocation = false;
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final position = await _locationService.getCurrentLocation();
      if (position != null && position.latitude != null && position.longitude != null) {
        final address = await _locationService.getAddressFromLatLng(
          position.latitude!,
          position.longitude!,
        );
        setState(() => _location = address);
      } else {
        setState(() => _location = 'Dar es Salaam, Tanzania');
      }
    } catch (e) {
      setState(() => _location = 'Dar es Salaam, Tanzania');
    }
    setState(() => _isLoadingLocation = false);
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(context: context, initialTime: _selectedTime);
    if (time != null) setState(() => _selectedTime = time);
  }

  Future<void> _submitBooking() async {
    if (!_formKey.currentState!.validate()) return;

    final scheduledDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final booking = ServiceRequest(
      id: '',
      clientId: (authProvider.userId ?? '').toString(),
      technicianId: widget.technician.id,
      categoryId: widget.technician.specialization,
      title: widget.technician.specialization,
      description: _descriptionController.text,
      location: _location,
      preferredDate: scheduledDateTime,
      status: 'pending',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final success = await Provider.of<BookingProvider>(context, listen: false)
        .createBooking(booking);

    if (mounted) {
      if (success) {
        Helpers.showSnackBar(context, 'Booking request sent successfully!');
        Navigator.pop(context);
      } else {
        Helpers.showSnackBar(context, 'Failed to create booking', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Service')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person, color: Color(0xFF2563EB)),
                  title: Text(widget.technician.user?.fullName ?? 'Unknown'),
                  subtitle: Text(widget.technician.specialization),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Service Description', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Describe the work you need...',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Please describe the service' : null,
              ),
              const SizedBox(height: 16),
              const Text('Schedule', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _selectDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(Helpers.formatDate(_selectedDate)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _selectTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(_selectedTime.format(context)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Location', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _isLoadingLocation
                  ? const Center(child: CircularProgressIndicator())
                  : TextFormField(
                      initialValue: _location,
                      onChanged: (value) => _location = value,
                      decoration: const InputDecoration(
                        hintText: 'Your location',
                        prefixIcon: Icon(Icons.location_on),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Enter your location' : null,
                    ),
              const SizedBox(height: 24),
              Consumer<BookingProvider>(
                builder: (context, provider, _) {
                  return CustomButton(
                    text: 'Confirm Booking',
                    onPressed: _submitBooking,
                    isLoading: provider.isLoading,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
} 
