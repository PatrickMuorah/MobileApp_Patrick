import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/event_model.dart';
import 'package:capstone_patrick/features/users/providers/event_provider.dart';
import '../../users/providers/auth_provider.dart';
import '../../maps/services/map_service.dart';
import '../../photos/services/photo_service.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});
  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _mapService = MapService();
  final _photoService = PhotoService();

  String _selectedType = 'event';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedReminder = '30 minutes before';
  bool _isSaving = false;
  LatLng _currentLocation = const LatLng(33.5732, -85.0985);
  bool _isFetchingLocation = false;
  File? _photo;
  bool _isPhotoBusy = false;

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _takePhoto() async {
    setState(() => _isPhotoBusy = true);
    final file = await _photoService.takePhoto();
    if (file != null && mounted) {
      await FileImage(file).evict();
      setState(() => _photo = file);
    }
    if (mounted) setState(() => _isPhotoBusy = false);
  }

  Future<void> _deletePhoto() async {
    if (_photo == null) return;
    await _photoService.deletePhoto(_photo!);
    if (mounted) setState(() => _photo = null);
  }

  Future<void> _confirmDeletePhoto() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete photo?'),
        content: const Text('This will permanently delete the photo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) await _deletePhoto();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    final result = await _mapService.getCurrentLocation();

    if (result == null) {
      _showMessage('Cannot resolve your location. Check permissions.');
    } else {
      if (mounted) {
        setState(() {
          _currentLocation = result['latLng'];
          _locationController.text = result['address'];
        });
      }
    }
    if (mounted) setState(() => _isFetchingLocation = false);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _selectedTime);
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _saveEvent() async {
    if (_titleController.text.trim().isEmpty) {
      _showMessage('Please enter a title');
      return;
    }

    setState(() => _isSaving = true);
    final combinedDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    final userId = context.read<AuthProvider>().user?.uid ?? '';

    final newEvent = EventModel(
      eventId: const Uuid().v4(),
      title: _titleController.text.trim(),
      type: _selectedType,
      location: _locationController.text.trim(),
      timeInfo: combinedDateTime,
      userId: userId,
    );

    try {
      await context.read<EventProvider>().addEvent(newEvent);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _showMessage('Could not save the event. Please try again...');
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('New item', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Row(children: [
                  _buildTypeTab('event', 'Event'),
                  _buildTypeTab('appointment', 'Appt.'),
                  _buildTypeTab('deadline', 'Deadline'),
                ]),
              ),
              const SizedBox(height: 24),

              _buildTextFieldLabel('Title'),
              TextField(
                controller: _titleController,
                decoration: _inputDecoration(hint: 'e.g. Dinner Night'),
              ),
              const SizedBox(height: 18),

              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _buildTextFieldLabel('Date'),
                    InkWell(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                        decoration: _boxDecoration(),
                        child: Row(children: [
                          const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(DateFormat('MMM d, yyyy').format(_selectedDate)),
                        ]),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _buildTextFieldLabel('Time'),
                    InkWell(
                      onTap: _pickTime,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                        decoration: _boxDecoration(),
                        child: Row(children: [
                          const Icon(Icons.access_time, size: 18, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(_selectedTime.format(context)),
                        ]),
                      ),
                    ),
                  ]),
                ),
              ]),
              const SizedBox(height: 16),

              _buildTextFieldLabel('Location'),
              TextField(
                controller: _locationController,
                decoration: _inputDecoration(
                  hint: 'School Cafeteria',
                  suffixIcon: _isFetchingLocation
                      ? const Padding(
                          padding: EdgeInsets.all(12.0),
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : IconButton(
                          icon: const Icon(Icons.my_location, color: Color(0xFF4A6B53)),
                          onPressed: _getCurrentLocation,
                          tooltip: 'Get Current Location',
                        ),
                ),
              ),
              const SizedBox(height: 16),

              Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FlutterMap(
                    key: ValueKey(_currentLocation),
                    options: MapOptions(
                      initialCenter: _currentLocation,
                      initialZoom: 15.0,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.capstone_patrick',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _currentLocation,
                            width: 40,
                            height: 40,
                            child: const Icon(Icons.location_on, color: Colors.red, size: 40),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildTextFieldLabel('Reminder'),
              DropdownButtonFormField<String>(
                value: _selectedReminder,
                decoration: _inputDecoration(),
                items: ['5 minutes before', '30 minutes before', '1 hour before', '1 day before']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedReminder = val);
                },
              ),
              const SizedBox(height: 24),

              _buildTextFieldLabel('Photo of the Place'),
              if (_photo == null)
                InkWell(
                  onTap: _isPhotoBusy ? null : _takePhoto,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: _isPhotoBusy
                        ? const Center(child: CircularProgressIndicator())
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_outlined, color: Colors.grey),
                              SizedBox(width: 8),
                              Text('Add a photo of the place', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                  ),
                )
              else
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _photo!,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        cacheWidth: 800,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.black54,
                            radius: 16,
                            child: IconButton(
                              icon: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                              onPressed: _isPhotoBusy ? null : _takePhoto,
                              padding: EdgeInsets.zero,
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            backgroundColor: Colors.redAccent,
                            radius: 16,
                            child: IconButton(
                              icon: const Icon(Icons.delete, size: 16, color: Colors.white),
                              onPressed: _confirmDeletePhoto,
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 32),

              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.grey),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('Cancel', style: TextStyle(color: Colors.black)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveEvent,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A6B53),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Save', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeTab(String type, String label) {
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF5F5F5) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.black : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.grey.shade300),
    );
  }
}