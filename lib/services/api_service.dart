import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking.dart'; // ✅ ต้อง import model ด้วย

class ApiService {
  static const String baseUrl = "http://10.0.2.2:3000/api"; // Android Emulator
  // ถ้าใช้มือถือจริง เปลี่ยนเป็น IP ของคอม เช่น "http://192.168.1.10:3000/api"

  // -------------------- REGISTER --------------------
  static Future<bool> register(
    String name,
    String email,
    String password,
  ) async {
    final url = Uri.parse("$baseUrl/auth/register");
    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": name, "email": email, "password": password}),
    );
    return res.statusCode == 201 || res.statusCode == 200;
  }

  // -------------------- LOGIN --------------------
  static Future<bool> login(String email, String password) async {
    final url = Uri.parse("$baseUrl/auth/login");
    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", data["token"]);
      return true;
    } else {
      return false;
    }
  }

  // -------------------- GET BOOKINGS --------------------
  static Future<List<Booking>> getBookings() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    final url = Uri.parse("$baseUrl/bookings");

    final res = await http.get(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Booking.fromJson(e)).toList();
    } else {
      throw Exception("ไม่สามารถดึงข้อมูลได้");
    }
  }

  // -------------------- CREATE BOOKING --------------------
  static Future<bool> createBooking(
    String room,
    DateTime start,
    DateTime end,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    final url = Uri.parse("$baseUrl/bookings");

    final res = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "roomName": room,
        "startTime": start.toIso8601String(),
        "endTime": end.toIso8601String(),
      }),
    );

    return res.statusCode == 201 || res.statusCode == 200;
  }

  // -------------------- UPDATE BOOKING --------------------
  static Future<bool> updateBooking(
    int id,
    String room,
    DateTime start,
    DateTime end,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    final url = Uri.parse("$baseUrl/bookings/$id");

    final res = await http.put(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "roomName": room,
        "startTime": start.toIso8601String(),
        "endTime": end.toIso8601String(),
      }),
    );

    return res.statusCode == 200;
  }

  // -------------------- DELETE BOOKING --------------------
  static Future<bool> deleteBooking(int id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    final url = Uri.parse("$baseUrl/bookings/$id");

    final res = await http.delete(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    return res.statusCode == 200;
  }
}
