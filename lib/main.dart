import 'package:flutter/material.dart';
import 'app.dart';
import 'services/avatar_server.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AvatarServer.start();
  runApp(const FluentMotionApp());
}
