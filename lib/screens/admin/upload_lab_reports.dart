import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:testing/screens/admin/admin_home_screen.dart';
import 'package:testing/services/api_service.dart'; // your API service

class AdminUploadReportScreen extends StatefulWidget {
  const AdminUploadReportScreen({super.key});

  @override
  State<AdminUploadReportScreen> createState() =>
      _AdminUploadReportScreenState();
}

class _AdminUploadReportScreenState extends State<AdminUploadReportScreen> {
  String? selectedPatient;
  String? selectedDoctor;
  File? selectedFile;
  List patients = [];
  List doctors = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchPatients();   // ✅ load patients when screen opens
    _loadDoctors();    // ✅ load doctors when screen opens
  }

  Future<void> fetchPatients() async {
    final response = await ApiServices().getAllUsers();
    final data = response;
    setState(() {
      patients = data;
    });
  }

  Future<void> _loadDoctors() async {
    final response = await ApiServices.getDoctorList();
    setState(() {
      doctors = response;
    });
  }

  // Pick PDF file
  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf','jpg','png','jpeg'],
    );
    if (result != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
      });
    }
  }

  // Upload API Call
  Future<void> uploadReport() async {
   if (selectedPatient == null ||
        selectedDoctor == null ||
        selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select patient, doctor and file")),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      bool success = await ApiServices.uploadReport(
        patientId: selectedPatient!,
        doctorId: selectedDoctor!,
        file: selectedFile!
      );

      if (success) {
        // Navigate to Admin Dashboard
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Document Uploaded Successfully")),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Upload failed. Try again.")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload Lab Report"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Patient Dropdown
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
                });
              },
              decoration: InputDecoration(
                labelText: "Select Patient",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField(
              value: selectedDoctor,
              items: doctors
                  .map((doc) => DropdownMenuItem(
                value: doc["_id"],
                child: Text(doc["name"]),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedDoctor = value as String?;
                });
              },
              decoration: InputDecoration(
                labelText: "Select Doctor",
                prefixIcon: Icon(Icons.medical_services),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),


            // File Picker
            ElevatedButton.icon(
              icon: const Icon(Icons.attach_file),
              label: Text(selectedFile == null
                  ? "Select File"
                  : "Selected: ${selectedFile!.path.split('/').last}"),
              onPressed: pickFile,
            ),
            const SizedBox(height: 24),

            // Upload Button
            ElevatedButton.icon(
              icon: isLoading
                  ? const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              )
                  : const Icon(Icons.cloud_upload),
              label: Text(isLoading ? "Uploading..." : "Upload Report"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: isLoading ? null : uploadReport,
            ),
          ],
        ),
      ),
    );
  }
}
