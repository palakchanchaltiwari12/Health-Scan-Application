import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testing/utitls/utils.dart';
import '../../services/api_service.dart';

class PrescriptionScreen extends StatefulWidget {
  const PrescriptionScreen({super.key});

  @override
  State<PrescriptionScreen> createState() => _PrescriptionScreenState();
}

class _PrescriptionScreenState extends State<PrescriptionScreen> {
  late Future<List<dynamic>> _prescriptions;

  @override
  void initState() {
    super.initState();
    // Assuming a doctor's user ID is used to fetch prescriptions
    _prescriptions = ApiServices().getPrescriptions(Utils.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Prescriptions",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _prescriptions,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No prescriptions found"));
          }

          final prescriptions = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: prescriptions.length,
            itemBuilder: (context, index) {
              final presc = prescriptions[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Patient name
                      if (presc['appointmentId'] != null && presc['appointmentId']['patientName'] != null)
                        Row(
                          children: [
                            const Icon(Icons.person, color: Colors.teal),
                            const SizedBox(width: 8),
                            Text(
                              "Patient: ${presc['appointmentId']['patientName']}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 8),

                      // Doctor's name (for verification)
                      if (presc['doctorName'] != null)
                        Row(
                          children: [
                            const Icon(Icons.medical_services, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              "Doctor: Dr. ${presc['doctorName']}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 12),

                      // Appointment date
                      if (presc['appointmentId'] != null && presc['appointmentId']['date'] != null)
                        Row(
                          children: [
                            const Icon(Icons.date_range, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              "Date: ${presc['appointmentId']['date']}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 12),

                      // Appointment time
                      if (presc['appointmentId'] != null && presc['appointmentId']['timeSlot'] != null)
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            Text(
                              "Time: ${presc['appointmentId']['timeSlot']}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 12),

                      // Prescription details
                      const Text(
                        "Prescription:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        presc['prescription'] ?? "No prescription details available",
                        style: const TextStyle(fontSize: 14),
                      ),

                      const SizedBox(height: 12),

                      // Notes (optional)
                      if (presc['notes'] != null && presc['notes'].toString().isNotEmpty)
                        Text(
                          "Notes: ${presc['notes']}",
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}