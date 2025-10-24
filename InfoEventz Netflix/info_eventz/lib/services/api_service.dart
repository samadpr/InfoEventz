import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  static const String baseUrl = 'https://netflix.infoeventz.com/api';

  void initialize() {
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
  }

  Future<bool> checkConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  Future<Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      if (!await checkConnectivity()) {
        throw DioException(
          requestOptions: RequestOptions(path: endpoint),
          error: 'No internet connection',
          type: DioExceptionType.connectionError,
        );
      }

      // Add logging for debugging
      print('Sending GET request to $endpoint with params: $queryParameters');

      return await _dio.get(endpoint, queryParameters: queryParameters);
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> post(String endpoint, {Map<String, dynamic>? data}) async {
    try {
      if (!await checkConnectivity()) {
        throw DioException(
          requestOptions: RequestOptions(path: endpoint),
          error: 'No internet connection',
          type: DioExceptionType.connectionError,
        );
      }
      return await _dio.post(endpoint, data: data);
    } catch (e) {
      rethrow;
    }
  }

  // Future<Response> put(String endpoint, {Map<String, dynamic>? data}) async {
  //   try {
  //     if (!await checkConnectivity()) {
  //       throw DioException(
  //         requestOptions: RequestOptions(path: endpoint),
  //         error: 'No internet connection',
  //         type: DioExceptionType.connectionError,
  //       );
  //     }
  //     return await _dio.put(endpoint, data: data);
  //   } catch (e) {
  //     rethrow;
  //   }
  // }
}
