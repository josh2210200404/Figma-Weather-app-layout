import 'dart:math';
import 'package:flutter/material.dart';

class WeatherBackground extends StatelessWidget {
  final String weatherCondition;
  final double temperature;
  final Widget child;

  const WeatherBackground({
    super.key,
    required this.weatherCondition,
    required this.temperature,
    required this.child,
  });

  Color _getBackgroundColor() {
    // Determine background based on weather condition
    final condition = weatherCondition.toLowerCase();

    if (condition.contains('rain') || condition.contains('drizzle')) {
      return const Color(0xFF64B5F6); // Blue for rainy
    }

    if (condition.contains('snow') || condition.contains('sleet')) {
      return const Color(0xFF90CAF9); // Light blue for snowy
    }

    if (condition.contains('clear') || condition.contains('sun')) {
      // Hot temperatures for clear skies
      if (temperature > 25) {
        return const Color(0xFFFFAB40); // Orange for hot
      }
      return const Color(0xFF4FC3F7); // Light blue for clear and mild
    }

    if (condition.contains('cloud')) {
      return const Color(0xFFB0BEC5); // Gray for cloudy
    }

    if (condition.contains('thunder') || condition.contains('storm')) {
      return const Color(0xFF78909C); // Dark gray for storms
    }

    // Default background
    return const Color(0xFF64B5F6);
  }

  List<Color> _getGradientColors() {
    final baseColor = _getBackgroundColor();

    // Create a gradient with variations of the base color
    return [baseColor.withOpacity(0.9), baseColor.withOpacity(0.7)];
  }

  Widget _buildWeatherDecoration() {
    final condition = weatherCondition.toLowerCase();

    if (condition.contains('rain') || condition.contains('drizzle')) {
      return _RainEffect();
    }

    if (condition.contains('snow')) {
      return _SnowEffect();
    }

    if (condition.contains('clear') || condition.contains('sun')) {
      return _SunEffect();
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Gradient background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _getGradientColors(),
            ),
          ),
        ),
        // Weather-specific effects
        _buildWeatherDecoration(),
        // Content
        child,
      ],
    );
  }
}

class _RainEffect extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: MediaQuery.of(context).size,
      painter: _RainPainter(),
    );
  }
}

class _SnowEffect extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: MediaQuery.of(context).size,
      painter: _SnowPainter(),
    );
  }
}

class _SunEffect extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: MediaQuery.of(context).size,
      painter: _SunPainter(),
    );
  }
}

class _RainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 2;

    // Draw raindrops
    for (int i = 0; i < 50; i++) {
      final x = (i * 30.0) % size.width;
      final y = (i * 10.0) % size.height;

      canvas.drawLine(Offset(x, y), Offset(x - 5, y + 10), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SnowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.8);

    // Draw snowflakes
    for (int i = 0; i < 30; i++) {
      final x = (i * 40.0) % size.width;
      final y = (i * 20.0) % size.height;

      canvas.drawCircle(Offset(x, y), 3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SunPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.yellow.withOpacity(0.3);

    // Draw sun rays in top corner
    final center = Offset(size.width * 0.8, size.height * 0.2);

    canvas.drawCircle(center, 50, paint);

    // Draw sun rays
    paint.strokeWidth = 3;
    for (int i = 0; i < 8; i++) {
      final angle = (i * 45) * pi / 180;
      final startX = center.dx + 60 * cos(angle);
      final startY = center.dy + 60 * sin(angle);
      final endX = center.dx + 80 * cos(angle);
      final endY = center.dy + 80 * sin(angle);

      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
