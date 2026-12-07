import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/ride.dart';

/// Single source of truth of the app.
///
/// There is deliberately NO backend: every ride comes from the bundled asset
/// `assets/data/rides.json`. [loadRides] decodes the file each time it is
/// called and returns a brand-new list, so screens can keep and edit their own
/// copy without ever corrupting the seed data.
class RideRepository {
  const RideRepository();

  /// Must match the path declared under `flutter: assets:` in `pubspec.yaml`.
  static const String _assetPath = 'assets/data/rides.json';

  /// Reads the JSON asset and converts it into a list of [Ride] objects.
  ///
  /// `async/await` is required because Flutter loads assets asynchronously
  /// (they live inside the app bundle, not in RAM yet).
  Future<List<Ride>> loadRides() async {
    // 1. Raw text of the file.
    final String raw = await rootBundle.loadString(_assetPath);

    // 2. Decode the JSON array: [{"id": "r01", ...}, ...].
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;

    // 3. Map every entry to an immutable Ride (which also builds its Driver).
    return decoded
        .map((dynamic item) => Ride.fromJson(item as Map<String, dynamic>))
        .toList(growable: true);
  }
}
