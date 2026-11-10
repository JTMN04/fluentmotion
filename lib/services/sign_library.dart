import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/sign.dart';

class SignLibrary {
  final Map<String, Sign> _byWord = {};

  Future<void> load() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final paths = manifest.listAssets().where(
      (p) => p.startsWith('assets/signs/') && p.endsWith('.json'),
    );

    for (final path in paths) {
      try {
        final json =
            jsonDecode(await rootBundle.loadString(path))
                as Map<String, dynamic>;
        final id = path.split('/').last.replaceAll('.json', '');
        final sign = Sign.fromJson(id, json);
        for (final word in sign.words) {
          _byWord[word] = sign;
        }
      } catch (error) {
        debugPrint('Could not load sign $path: $error');
      }
    }
    debugPrint('Sign library: ${_byWord.length} words loaded');
  }

  List<Sign> signsFor(String text) {
    final result = <Sign>[];
    final words = text
        .toLowerCase()
        .split(RegExp(r"[^a-z0-9']+"))
        .where((w) => w.isNotEmpty);
    for (final word in words) {
      final sign = _byWord[word];
      if (sign != null) result.add(sign);
    }
    return result;
  }
}
