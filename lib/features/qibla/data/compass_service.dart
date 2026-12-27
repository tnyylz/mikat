import 'package:compassx/compassx.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Normalized compass sensor reading.
class CompassReading {
  const CompassReading({
    required this.headingDegrees,
    required this.accuracyDegrees,
    required this.shouldCalibrate,
  });

  final double headingDegrees;
  final double accuracyDegrees;
  final bool shouldCalibrate;
}

/// Abstraction over platform compass sensors for clean testing.
abstract interface class CompassService {
  Stream<CompassReading> get readings;
}

/// Live compass implementation backed by `compassx`.
class CompassXService implements CompassService {
  const CompassXService();

  @override
  Stream<CompassReading> get readings => CompassX.events.map(
        (event) => CompassReading(
          headingDegrees: event.heading,
          accuracyDegrees: event.accuracy,
          shouldCalibrate: event.shouldCalibrate,
        ),
      );
}

final compassServiceProvider = Provider<CompassService>(
  (ref) => const CompassXService(),
);
