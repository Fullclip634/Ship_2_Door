import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late Dio _dio;
  String? _token;

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: kIsWeb ? AppConstants.webBaseUrl : AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            // Token expired - could trigger logout
          }
          return handler.next(error);
        },
      ),
    );
  }

  void setToken(String? token) {
    _token = token;
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  // ─── Auth ────────────────────────────────────────────
  Future<Response> login(String email, String password) {
    return _dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
  }

  Future<Response> register(Map<String, dynamic> data) {
    return _dio.post('/auth/register', data: data);
  }

  Future<Response> googleSignIn(String idToken) {
    return _dio.post('/auth/google', data: {'id_token': idToken});
  }

  Future<Response> getProfile() {
    return _dio.get('/auth/me');
  }

  Future<Response> updateProfile(Map<String, dynamic> data) {
    return _dio.put('/auth/profile', data: data);
  }

  Future<Response> changePassword(String currentPassword, String newPassword) {
    return _dio.put(
      '/auth/change-password',
      data: {'current_password': currentPassword, 'new_password': newPassword},
    );
  }

  // ─── Trips ───────────────────────────────────────────
  Future<Response> getTrips({String? status, int page = 1}) {
    return _dio.get(
      '/trips',
      queryParameters: {if (status != null) 'status': status, 'page': page},
    );
  }

  Future<Response> getTripById(int id) {
    return _dio.get('/trips/$id');
  }

  Future<Response> createTrip(Map<String, dynamic> data) {
    return _dio.post('/trips', data: data);
  }

  Future<Response> updateTrip(int id, Map<String, dynamic> data) {
    return _dio.put('/trips/$id', data: data);
  }

  Future<Response> updateTripStatus(int id, String status) {
    return _dio.put('/trips/$id/status', data: {'status': status});
  }

  Future<Response> postTripUpdate(int id, String message, String updateType) {
    return _dio.post(
      '/trips/$id/updates',
      data: {'message': message, 'update_type': updateType},
    );
  }

  Future<Response> deleteTrip(int id) {
    return _dio.delete('/trips/$id');
  }

  // ─── Bookings ────────────────────────────────────────
  Future<Response> getBookings({
    int? tripId,
    String? pickupStatus,
    String? deliveryStatus,
    String? paymentStatus,
    int page = 1,
  }) {
    return _dio.get(
      '/bookings',
      queryParameters: {
        if (tripId != null) 'trip_id': tripId,
        if (pickupStatus != null) 'pickup_status': pickupStatus,
        if (deliveryStatus != null) 'delivery_status': deliveryStatus,
        if (paymentStatus != null) 'payment_status': paymentStatus,
        'page': page,
      },
    );
  }

  Future<Response> getBookingById(int id) {
    return _dio.get('/bookings/$id');
  }

  Future<Response> trackBooking(String code) {
    return _dio.get('/bookings/track/$code');
  }

  Future<Response> createBooking(Map<String, dynamic> data) {
    return _dio.post('/bookings', data: data);
  }

  Future<Response> updateBooking(int id, Map<String, dynamic> data) {
    return _dio.put('/bookings/$id', data: data);
  }

  Future<Response> updatePickupStatus(int id, Map<String, dynamic> data) {
    return _dio.put('/bookings/$id/pickup-status', data: data);
  }

  Future<Response> updateDeliveryStatus(int id, String status) {
    return _dio.put(
      '/bookings/$id/delivery-status',
      data: {'delivery_status': status},
    );
  }

  Future<Response> updatePayment(int id, Map<String, dynamic> data) {
    return _dio.put('/bookings/$id/payment', data: data);
  }

  // ─── Announcements ──────────────────────────────────
  Future<Response> getAnnouncements() {
    return _dio.get('/announcements');
  }

  Future<Response> createAnnouncement(Map<String, dynamic> data) {
    return _dio.post('/announcements', data: data);
  }

  Future<Response> updateAnnouncement(int id, Map<String, dynamic> data) {
    return _dio.put('/announcements/$id', data: data);
  }

  Future<Response> deleteAnnouncement(int id) {
    return _dio.delete('/announcements/$id');
  }

  // ─── Notifications ──────────────────────────────────
  Future<Response> getNotifications({int page = 1, bool unreadOnly = false}) {
    return _dio.get(
      '/notifications',
      queryParameters: {'page': page, if (unreadOnly) 'unread_only': 'true'},
    );
  }

  Future<Response> markNotificationRead(int id) {
    return _dio.put('/notifications/$id/read');
  }

  Future<Response> markAllNotificationsRead() {
    return _dio.put('/notifications/read-all');
  }

  // ─── Dashboard ──────────────────────────────────────
  Future<Response> getDashboardStats() {
    return _dio.get('/dashboard/stats');
  }

  Future<Response> getRecentBookings() {
    return _dio.get('/dashboard/recent-bookings');
  }

  Future<Response> getCustomerStats() {
    return _dio.get('/dashboard/customer-stats');
  }
}
