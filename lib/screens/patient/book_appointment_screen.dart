import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/api_service.dart';

class BookAppointmentScreen extends StatefulWidget {
  const BookAppointmentScreen({super.key});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  String? selectedDoctorId;
  String? selectedTimeSlot;
  DateTime? selectedDate;
  String? patientId;
  String? patientNM;

  bool isLoading = false;
  List<Map<String, dynamic>> doctors = [];
  List<String> bookedSlots = [];

  final List<String> allSlots = [
    "09:00 AM", "09:30 AM", "10:00 AM", "10:30 AM",
    "11:00 AM", "11:30 AM", "12:00 PM", "12:30 PM",
    "01:00 PM", "01:30 PM", "02:00 PM", "02:30 PM",
    "03:00 PM", "03:30 PM", "04:00 PM", "04:30 PM",
  ];

  @override
  void initState() {
    super.initState();
    _loadPatientInfo();
    _loadDoctors();
  }

  Future<void> _loadPatientInfo() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      patientId = prefs.getString('userId');
      patientNM = prefs.getString("name");
    });
  }

  Future<void> _loadDoctors() async {
    final response = await ApiServices.getDoctorList();
    setState(() {
      doctors = response;
    });
  }

  Future<void> _fetchBookedSlots() async {
    if (selectedDoctorId == null || selectedDate == null) return;

    final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate!);
    /*final response = await ApiServices.getDoctorAppointments(
      doctorId: selectedDoctorId!,
      date: dateStr,
    );*/

    setState(() {
      bookedSlots = [];
    });
  }

  void _submitBooking() async {
    if (selectedDoctorId == null || selectedTimeSlot == null || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() => isLoading = true);

    final response = await ApiServices.bookAppointment(
      doctorId: selectedDoctorId!,
      patientId: prefs.getString('userId'),
      patientName: prefs.getString('name'),
      date: DateFormat('yyyy-MM-dd').format(selectedDate!),
      timeSlot: selectedTimeSlot!,
    );

    setState(() => isLoading = false);

    if (response.statusCode == 201) {
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Appointment booked successfully")),
      );
    } else {
      final error = jsonDecode(response.body)['message'] ?? 'Failed';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $error")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B2E3F), // App dark theme
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Book Appointment", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Select Doctor:", style: TextStyle(color: Color(0xFFFDF3E7), fontSize: 16)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              dropdownColor: const Color(0xFF0B2E3F),
              iconEnabledColor: Colors.white,
              value: selectedDoctorId,
              items: doctors.map((doc) {
                final id = doc['_id'].toString(); // ✅ Explicitly cast to String
                return DropdownMenuItem<String>(
                  value: id,
                  child: Text(
                    "${doc['name']} (${doc['specialization']})",
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  selectedDoctorId = val;
                  selectedTimeSlot = null;
                  bookedSlots = [];
                  selectedDate = null;
                });
              },
              decoration: const InputDecoration(
                filled: true,
                fillColor: Colors.white10,
                border: OutlineInputBorder(),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white)),
              ),
            ),

            const SizedBox(height: 20),
            const Text("Select Date:", style: TextStyle(color: Color(0xFFFDF3E7), fontSize: 16)),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A085)),
              icon: const Icon(Icons.calendar_today, color: Colors.white),
              label: Text(
                selectedDate == null
                    ? "Choose Date"
                    : DateFormat('EEE, dd MMM yyyy').format(selectedDate!),
                style: const TextStyle(color: Colors.white),
              ),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (picked != null) {
                  setState(() {
                    selectedDate = picked;
                    selectedTimeSlot = null;
                  });
                  _fetchBookedSlots();
                }
              },
            ),

            const SizedBox(height: 20),
            const Text("Select Time Slot:", style: TextStyle(color: Color(0xFFFDF3E7), fontSize: 16)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: allSlots.map((slot) {
                final isBooked = bookedSlots.contains(slot);
                final isSelected = selectedTimeSlot == slot;

                return ChoiceChip(
                  label: Text(slot,
                      style: TextStyle(color: isBooked ? Colors.grey : Colors.white)),
                  selected: isSelected,
                  selectedColor: const Color(0xFF27AE60),
                  backgroundColor: isBooked ? Colors.grey.shade700 : const Color(0xFF2980B9),
                  onSelected: isBooked ? null : (_) => setState(() => selectedTimeSlot = slot),
                );
              }).toList(),
            ),

            const Spacer(),
            ElevatedButton(
              onPressed: isLoading ? null : _submitBooking,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE67E22)),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Confirm Appointment", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    );
  }
}
