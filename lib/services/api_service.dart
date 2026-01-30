import 'dart:convert';
import 'dart:io';
import "package:http/http.dart" as http;
import 'package:testing/utitls/utils.dart';

class ApiServices {
  static const String baseUrl = "https://api-health-sync.onrender.com/api";

  /*
    * Register Api Function which is register patient
    *  */
  static Future<http.Response> registerUser(Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/auth/register');
    return await http.post(url, headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
  }

  /*
    * Here the login function which is called from login screen
    * in this function we make an api call to login user
    * 1. Here Future is used because of http call - in flutter we use future when it's need to make an api call
    * 2. in parameter we passed out json object which is in key , value pair
    * 3. using async await because of the api call
    * 4. finally make an api call using Post  which is convert it to uri and make an api call
    * 5. at last we return the response  which we get from api
    * */
  static Future<http.Response> loginUser(Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/auth/login');
    return await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
  }

  /*
  * This method is for add doctor which is performed by admin
  * 1. here, in parameter we add jwt token to verify that its admin only who can register doctors
  * 2. same as above metohds json object is passed here and then using post we make an api call
  * */
  Future<http.Response> addDoctor(Map<String, dynamic> data,String token,) async {
    final url = Uri.parse('$baseUrl/admin/add-doctor');
    return await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );
  }

  // 🛠 Forgot password API
  static Future<http.Response> forgotPassword({required String email,required String newPassword,}) async {
    final url = Uri.parse('$baseUrl/auth/forgot-password');

    return await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "email": email,
        "newPassword": newPassword,
      }),
    );
  }

  static Future<http.Response> bookAppointment({
    required String? patientId,
    required String? patientName,
    required String doctorId,
    required String date,
    required String timeSlot,
  }) async {
    final url = Uri.parse('$baseUrl/appointments/book');

    return await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'patientId': patientId,
        'patientName':patientName,
        'doctorId': doctorId,
        'date': date,
        'timeSlot': timeSlot,
      }),
    );
  }

  static Future<http.Response> rescheduleAppointment(
    String appointmentId,
    String newDate,
    String newTimeSlot,
  ) async {
    final url = Uri.parse('$baseUrl/appointments/reschedule');

    return await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'appointmentId': appointmentId,
        'newDate': newDate,
        'newTimeSlot': newTimeSlot,
      }),
    );
  }

  static Future<List<Map<String, dynamic>>> getDoctorList() async {
    final response = await http.get(Uri.parse('$baseUrl/users/doctors'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getDoctorAppointments(String doctorId) async {
    final response = await http.get(Uri.parse('$baseUrl/appointments/doctor?doctorId=$doctorId'));
    if (response.statusCode == 200) {
      final data = List<Map<String, dynamic>>.from(jsonDecode(response.body));
      return data;
    }
    return [];
  }

  // ✅ Get all appointments for a user
  static Future<List<dynamic>> getAppointments(String userId) async {
    final url = Uri.parse("$baseUrl/appointments/user/$userId");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // If backend returns { appointments: [...] }
      if (data is Map<String, dynamic> && data.containsKey("appointments")) {
        return data["appointments"];
      }

      // If backend returns just an array [...]
      if (data is List) {
        return data;
      }
return [];
    } else {
      throw Exception("Failed to load appointments");
    }
  }

  // ✅ Update appointment (reschedule / status update)
  static Future<bool> updateAppointment(String appointmentId, Map<String, dynamic> data) async {
    final url = Uri.parse("$baseUrl/appointments/reschedule/");
    final response = await http.put(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  // ✅ Delete appointment
  static Future<bool> deleteAppointment(String appointmentId) async {
    final url = Uri.parse("$baseUrl/appointments/cancel");
        final response = await http.delete(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"appointmentId": appointmentId}), // send in body
    );
    if (response.statusCode == 200) {
      return true;
    } else {
      return false;
    }
  }

  Future<List<dynamic>> getPrescriptions(String docId) async {
    final url = Uri.parse("$baseUrl/prescriptions/doctor/$docId");

    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body)["data"];
    } else {
      throw Exception("Failed to load prescriptions");
    }
  }

  // Method to get prescriptions for a specific patient
  static Future<List<dynamic>> getPrescriptionsForPatient(String patientId) async {
    final url = Uri.parse("$baseUrl/prescriptions/patient/$patientId/prescriptions");

    final response = await http.get(
      url,
      headers: {
        "Content-Type": "application/json"
      },
    );

    if (response.statusCode == 200) {
      // Parse and return the list of prescriptions
      return jsonDecode(response.body)["data"];
    } else {
      // Handle error
      throw Exception("Failed to load prescriptions for Patient $patientId");
    }
  }

    static Future<Map<String, dynamic>> getDashboardCounts() async {
      try {
        final response = await http.get(
          Uri.parse("$baseUrl/admin/counts"),
          headers: {
            "Content-Type": "application/json",
          },
        );

        if (response.statusCode == 200) {
          // Parse JSON response into a Map
          return json.decode(response.body);
        } else {
          throw Exception("Failed to load dashboard counts");
        }
      } catch (e) {
        throw Exception("Error fetching counts: $e");
      }
    }

  Future<List<dynamic>> getAllUsers() async {
    final response = await http.get(Uri.parse("$baseUrl/users/all"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['data'];
    } else {
      return [];
    }
  }

  Future<Map<String, dynamic>> addPrescription({
    required String? doctorId,
    required String appointmentId,
    required String prescription,
    required String? patientId
  }) async {
    final url = Uri.parse("$baseUrl/prescriptions/addPrescription");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "doctorId": doctorId,
          "appointmentId": appointmentId,
          "prescription": prescription,
          "patientId": patientId,
        }),
      );

      if (response.statusCode == 200) {
        return {
          "success": true,
          "data": jsonDecode(response.body),
        };
      } else {
        return {
          "success": false,
          "message": jsonDecode(response.body)["message"] ??
              "Failed to add prescription",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": e.toString(),
      };
    }
  }


  static Future<bool> uploadReport({
    required String patientId,
    required String doctorId,
    required File file,
  }) async {
    var uri = Uri.parse("$baseUrl/reports/upload");

    var request = http.MultipartRequest("POST", uri);
    request.fields['userId'] = patientId;
    request.fields['doctorId'] = doctorId;
    request.files.add(
      await http.MultipartFile.fromPath("report", file.path)
    );

    var response = await request.send();

    if (response.statusCode == 201) {
      return true;
    } else {
      return false;
    }
  }

  Future<Map<String, dynamic>> getReportsByUser(String userId) async {
    try {
      final response = await http.post(
          Uri.parse("$baseUrl/reports/reports"),
          headers: {
            "Content-Type": "application/json",
          },
          body: json.encode({
            "id": userId,
            "role": Utils.role, // 'user' or 'doctor'
          }));

      if (response.statusCode == 200) {
        return json.decode(response.body); // will contain {success: true, data: [...]}
      } else {
        throw Exception("Failed to fetch reports. Code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching reports: $e");
    }
  }
}

