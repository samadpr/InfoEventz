import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info_eventz/app.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:info_eventz/services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Permission.camera.request();

  // Initialize API service
  ApiService().initialize();

  runApp(const ProviderScope(child: InfoEventzApp()));
}
