import 'package:flutter/material.dart';
import 'package:testing/utitls/utils.dart';
import '../../services/api_service.dart';

class LabReportsScreen extends StatefulWidget {
  const LabReportsScreen({super.key});

  @override
  State<LabReportsScreen> createState() => _LabReportsScreenState();
}

class _LabReportsScreenState extends State<LabReportsScreen> {
  List reports = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchReports();
  }

  Future<void> fetchReports() async {
    try {
      final response = await ApiServices().getReportsByUser(Utils.userId);
      setState(() {
        reports = response["data"]; // API expected: {success, data: []}
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching reports: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Lab Reports")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : reports.isEmpty
          ? const Center(child: Text("No reports available"))
          : ListView.builder(
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final report = reports[index];
          final fileUrl = reports[0]["fileUrl"];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text("Doctor: ${report["doctorName"]}"),
              subtitle: Text("Uploaded: ${report["uploadedAt"]}"),
              trailing: const Icon(Icons.arrow_forward),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ReportViewerScreen(fileUrl: fileUrl),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Report Viewer Screen (Images only)
class ReportViewerScreen extends StatelessWidget {
  final String fileUrl;

  const ReportViewerScreen({super.key, required this.fileUrl});

  bool isImage(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith(".png") ||
        lower.endsWith(".jpg") ||
        lower.endsWith(".jpeg") ||
        lower.endsWith(".gif") ||
        lower.endsWith(".bmp") ||
        lower.endsWith(".webp");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Viewer")),
      body: isImage(fileUrl)
          ? InteractiveViewer(
        panEnabled: true,
        minScale: 0.5,
        maxScale: 4.0,
        child: Center(
          child: Image.network(
            fileUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: CircularProgressIndicator(),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Text("Failed to load image"),
              );
            },
          ),
        ),
      )
          : const Center(
        child: Text("Unsupported file format"),
      ),
    );
  }
}
