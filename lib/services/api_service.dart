import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/complaint_model.dart';

class ApiService {
  static const String baseUrl = "http://192.168.31.237:5000/api";

  // 🔐 Get Firebase Auth ID Token
  static Future<String?> getToken() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        String? token = await user.getIdToken(true); // 🔄 Force refresh
        print("✅ Firebase Token: $token"); // Debug only
        return token;
      }
    } catch (e) {
      print("❌ Error getting token: $e");
    }
    return null;
  }

  // 🚨 File a new complaint
  static Future<bool> fileComplaint(Complaint complaint) async {
    final url = Uri.parse("$baseUrl/complaints");
    final token = await getToken();

    if (token == null) {
      print("⚠️ Token is null. User not logged in?");
      return false;
    }

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              "userId": complaint.userId,
              "name": complaint.name,
              "category": complaint.category,
              "location": complaint.location,
              "description": complaint.description,
              "status": complaint.status ?? "Pending",
              // 🔄 Do NOT send timestamp (createdAt is handled by backend)
            }),
          )
          .timeout(const Duration(seconds: 20));

      print("📤 fileComplaint status: ${response.statusCode}");
      print("📤 fileComplaint response: ${response.body}");

      return response.statusCode == 201;
    } catch (e) {
      print("❌ Error in fileComplaint: $e");
      return false;
    }
  }

  // 📥 Get all complaints
  static Future<List<Complaint>> getAllComplaints() async {
    final url = Uri.parse("$baseUrl/complaints");
    final token = await getToken();
    if (token == null) throw Exception("Unauthorized");

    try {
      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      print("📥 getAllComplaints status: ${response.statusCode}");
      print("📥 getAllComplaints response: ${response.body}");

      if (response.statusCode == 200) {
        List<Complaint> complaints = [];
        Map<String, dynamic> data = jsonDecode(response.body);
        data.forEach((id, complaintData) {
          complaints.add(Complaint.fromJson(complaintData, id));
        });
        return complaints;
      } else {
        throw Exception("Failed to fetch complaints: ${response.body}");
      }
    } catch (e) {
      print("❌ Error in getAllComplaints: $e");
      rethrow;
    }
  }

  // 🔁 Update complaint status
  static Future<bool> updateComplaintStatus(String id, String status) async {
    final url = Uri.parse("$baseUrl/complaints/$id");
    final token = await getToken();
    if (token == null) {
      print("⚠️ Token is null in updateComplaintStatus");
      return false;
    }

    try {
      final response = await http
          .put(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({"status": status}),
          )
          .timeout(const Duration(seconds: 10));

      print("🔁 updateComplaintStatus status: ${response.statusCode}");
      print("🔁 updateComplaintStatus response: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("❌ Error in updateComplaintStatus: $e");
      return false;
    }
  }

  // ✅ Get complaints by the logged-in user
  static Future<List<Complaint>> getUserComplaints() async {
    final url = Uri.parse("$baseUrl/complaints/my-complaints");
    final token = await getToken();
    if (token == null) throw Exception("Unauthorized");

    try {
      final response = await http
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 15));

      print("📥 getUserComplaints status: ${response.statusCode}");
      print("📥 getUserComplaints response: ${response.body}");

      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        List<Complaint> complaints =
            data.map((item) {
              return Complaint.fromJson(item, item['id']);
            }).toList();
        return complaints;
      } else {
        throw Exception("Failed to fetch user complaints: ${response.body}");
      }
    } catch (e) {
      print("❌ Error in getUserComplaints: $e");
      rethrow;
    }
  }

  static Future<bool> updateComplaintDetails(
    String complaintId,
    Map<String, dynamic> data,
  ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("❌ No user logged in.");
        return false;
      }

      final token = await user.getIdToken();
      final response = await http.put(
        Uri.parse('$baseUrl/complaints/$complaintId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        print("✅ Complaint updated successfully");
        return true;
      } else {
        print(
          "❌ Failed to update complaint. Status: ${response.statusCode}, Body: ${response.body}",
        );
        return false;
      }
    } catch (e) {
      print("❌ Exception while updating complaint: $e");
      return false;
    }
  }

  static Future<void> deleteComplaint(String complaintId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/complaints/$complaintId'),
      headers: await _authHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete complaint');
    }
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    if (token == null) throw Exception("Unauthorized");
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }
}
