import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'package:testing/services/api_service.dart';

class AddPrescriptionScreen extends StatefulWidget {

  const AddPrescriptionScreen({super.key});

  @override
  State<AddPrescriptionScreen> createState() => _AddPrescriptionScreenState();
}

class _AddPrescriptionScreenState extends State<AddPrescriptionScreen> {
  List patients = [];
  List<Map<String, dynamic>> appointments = [];
  String? selectedPatient;
  String? selectedAppointment;
  final TextEditingController prescriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchPatients();
  }

  Future<void> fetchPatients() async {
    final response = await ApiServices().getAllUsers();
      final data = response;
      setState(() {
        patients = data;
      });
  }

  Future<void> fetchAppointments() async {
    if (selectedPatient == null) return;
    SharedPreferences pref = await SharedPreferences.getInstance();
    String? docId = pref.getString("userId");
    final response = await ApiServices().getDoctorAppointments(docId!);
      setState(() {
        appointments = List<Map<String, dynamic>>.from(response);
      });
  }

  Future<void> savePrescription() async {
    if (selectedPatient == null || selectedAppointment == null || prescriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }
    SharedPreferences pref = await SharedPreferences.getInstance();
    String? docId = pref.getString("userId");

    final response = await ApiServices().addPrescription(doctorId: docId,
      appointmentId: selectedAppointment!,
      prescription: prescriptionController.text,
      patientId: selectedPatient
    );

    if (response["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Prescription added successfully")),
      );
      prescriptionController.clear();
      setState(() {
        selectedPatient = null;
        selectedAppointment = null;
        appointments = [];
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response["message"] ?? "Error adding prescription")),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Prescription"),
        leading: Icon(Icons.note_add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField(
              value: selectedPatient,
              items: patients
                  .map((patient) => DropdownMenuItem(
                value: patient["_id"],
                child: Text(patient["name"]),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedPatient = value as String?;
                  selectedAppointment = null;
                  appointments = [];
                });
                fetchAppointments();
              },
              decoration: InputDecoration(
                labelText: "Select Patient",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: "Select Appointment",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.schedule, color: Colors.teal),
              ),
              value: selectedAppointment, // can be null initially
              items: appointments.map((appointment) {
                final patientName = appointment["patientName"] ?? "Unknown";
                final timeSlot = appointment["timeSlot"] ?? "N/A";
                final displayText = "$patientName - $timeSlot";

                return DropdownMenuItem<String>(
                  value: appointment["_id"], // appointment id
                  child: Text(displayText),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedAppointment = value; // selected id
                });
              },
            ),

            const SizedBox(height: 16),
            TextField(
              controller: prescriptionController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: "Enter Prescription",
                prefixIcon: Icon(Icons.edit),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: savePrescription,
              icon: Icon(Icons.save),
              label: Text("Save Prescription"),
              style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50)),
            )
          ],
        ),
      ),
    );
  }
}
