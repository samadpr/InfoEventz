import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:uuid/uuid.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  late Dio _headshotDio;
  
  static const String baseUrl = 'https://fii.infoeventz.com/api';
  static const String headshotBaseUrl = 'https://rfidapi-fii9.registration-system.fr';
  
  // Headshot API credentials
  static const String headshotUsername = 'apiuser';
  static const String headshotPassword = 'feraichaireesie3aiph7vahzoshaaPhahfee1iedaaf2ohvie9Maingoophai8ceHaeku8pieyohw3koleiba6eer2shaefu8Aseiquei4OosauS1seShos9YionahFieShei6ahgah9Choocee0ia7cee9aibie0cahpuehoo4Eiy5aetah9aeb4duGou9ef6ohw3ave5gooshaSh8thoo8oono3iebiejae7OhDeiciebaiPohtohngai0goh';
  
  final Uuid _uuid = const Uuid();
  bool _isInitialized = false;

  void initialize() {
    if (_isInitialized) return;
    _isInitialized = true;

    // Main API Dio instance
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ),
    );

    // Headshot API Dio instance with Basic Auth
    final basicAuth = 'Basic ${base64Encode(utf8.encode('$headshotUsername:$headshotPassword'))}';
    
    _headshotDio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Authorization': basicAuth,
        },
        responseType: ResponseType.bytes,
      ),
    );
  }

  Future<bool> checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  Options _withGuidHeader([Options? options]) {
    final guid = _uuid.v4();
    final headers = Map<String, dynamic>.from(options?.headers ?? {});
    headers['X-Request-Guid'] = guid;
    print('🔹 Request GUID: $guid');
    return (options ?? Options()).copyWith(headers: headers);
  }

  // Get guest by QR code
  Future<Response> getGuestByQR(String qrCode) async {
    initialize();
    try {
      if (!await checkConnectivity()) {
        throw DioException(
          requestOptions: RequestOptions(path: '/guest/'),
          error: 'No internet connection',
          type: DioExceptionType.connectionError,
        );
      }

      return await _dio.get(
        '/guest/',
        queryParameters: {'qr': qrCode},
        options: _withGuidHeader(),
      );
    } catch (e) {
      rethrow;
    }
  }

  // Check-in guest
  Future<Response> checkinGuest({
    required String guestToken,
    required int scannedByUserId,
    required String scannedByUsername,
  }) async {
    initialize();
    try {
      if (!await checkConnectivity()) {
        throw DioException(
          requestOptions: RequestOptions(path: '/guest-check-action/'),
          error: 'No internet connection',
          type: DioExceptionType.connectionError,
        );
      }

      return await _dio.post(
        '/guest-check-action/',
        data: {
          'guest_token': guestToken,
          'user_id': scannedByUserId,
          'checkin_status': 1, // Check-in
          // 'scanned_by_username': scannedByUsername,
        },
        options: _withGuidHeader(),
      );
    } catch (e) {
      rethrow;
    }
  }

  // Checkout guest
  Future<Response> checkoutGuest({
    required String guestToken,
    required int scannedByUserId,
    required String scannedByUsername,
  }) async {
    initialize();
    try {
      if (!await checkConnectivity()) {
        throw DioException(
          requestOptions: RequestOptions(path: '/guest-check-action/'),
          error: 'No internet connection',
          type: DioExceptionType.connectionError,
        );
      }

      return await _dio.post(
        '/guest-check-action/',
        data: {
          'guest_token': guestToken,
          'user_id': scannedByUserId,
          'checkin_status': 2, // Checkout
          // 'scanned_by_username': scannedByUsername,
        },
        options: _withGuidHeader(),
      );
    } catch (e) {
      rethrow;
    }
  }

  // Checkout all guests
  Future<Response> checkoutAll({
    required int userId,
    required String username,
    required String area,
  }) async {
    initialize();
    try {
      if (!await checkConnectivity()) {
        throw DioException(
          requestOptions: RequestOptions(path: '/checkout_all/'),
          error: 'No internet connection',
          type: DioExceptionType.connectionError,
        );
      }

      return await _dio.post(
        '/checkout_all/',
        data: {
          'user_id': userId,
          'username': username,
          'area': area,
          'checkout_all': true,
        },
        options: _withGuidHeader(),
      );
    } catch (e) {
      rethrow;
    }
  }

  // Get headshot image with Basic Auth
  Future<List<int>?> getHeadshotImage(String headshotUrl) async {
    initialize();
    try {
      if (!await checkConnectivity()) {
        return null;
      }

      final response = await _headshotDio.get(headshotUrl);
      
      if (response.statusCode == 200) {
        return response.data as List<int>;
      }
      return null;
    } catch (e) {
      print('❌ Failed to load headshot: $e');
      return null;
    }
  }

  Future<Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    initialize();
    try {
      if (!await checkConnectivity()) {
        throw DioException(
          requestOptions: RequestOptions(path: endpoint),
          error: 'No internet connection',
          type: DioExceptionType.connectionError,
        );
      }

      final url = endpoint.startsWith('/') ? endpoint : '/$endpoint';
      return await _dio.get(
        url,
        queryParameters: queryParameters,
        options: _withGuidHeader(options),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> post(
    String endpoint, {
    Map<String, dynamic>? data,
    Options? options,
  }) async {
    initialize();
    try {
      if (!await checkConnectivity()) {
        throw DioException(
          requestOptions: RequestOptions(path: endpoint),
          error: 'No internet connection',
          type: DioExceptionType.connectionError,
        );
      }

      final url = endpoint.startsWith('/') ? endpoint : '/$endpoint';
      return await _dio.post(
        url,
        data: data,
        options: _withGuidHeader(options),
      );
    } catch (e) {
      rethrow;
    }
  }
}