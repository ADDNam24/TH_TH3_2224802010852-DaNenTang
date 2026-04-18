import 'package:flutter/material.dart';
import '../models/weather_model.dart';

class DetailScreen extends StatelessWidget {
  final WeatherModel weather;
  const DetailScreen({super.key, required this.weather});

  Color _bgColor() {
    switch (weather.weatherMain.toLowerCase()) {
      case 'clear': return const Color(0xFF4FC3F7);
      case 'clouds': return const Color(0xFF78909C);
      case 'rain': case 'drizzle': return const Color(0xFF546E7A);
      case 'thunderstorm': return const Color(0xFF37474F);
      case 'snow': return const Color(0xFFB0BEC5);
      default: return const Color(0xFF42A5F5);
    }
  }

  Color _dotColor() {
    switch (weather.weatherMain.toLowerCase()) {
      case 'clear': return const Color(0xFFFF7043);
      case 'clouds': return const Color(0xFFBDBDBD);
      case 'rain': case 'drizzle': return const Color(0xFF42A5F5);
      case 'thunderstorm': return const Color(0xFFFFCA28);
      case 'snow': return Colors.white;
      default: return const Color(0xFFFF7043);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = _bgColor();
    final dot = _dotColor();
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [bg, bg.withOpacity(0.75)])),
        child: SafeArea(
          child: Column(children: [
            // Nút back
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white)),
            ),
            // Tên thành phố
            Text(weather.cityName,
              style: const TextStyle(color: Colors.white, fontSize: 28,
                  fontWeight: FontWeight.bold)),
            const SizedBox(height: 32),
            // Chấm tròn thời tiết
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(shape: BoxShape.circle, color: dot,
                boxShadow: [BoxShadow(color: dot.withOpacity(0.5), blurRadius: 20, spreadRadius: 5)]),
            ),
            const SizedBox(height: 28),
            // Nhiệt độ
            Text('${weather.temperature.toStringAsFixed(1)}°',
              style: const TextStyle(color: Colors.white, fontSize: 72,
                  fontWeight: FontWeight.w300)),
            // Mô tả
            Text(weather.description.toUpperCase(),
              style: const TextStyle(color: Colors.white70, fontSize: 15,
                  letterSpacing: 2, fontWeight: FontWeight.w500)),
            const SizedBox(height: 40),
            // Card thông tin chi tiết
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20)),
                padding: const EdgeInsets.all(20),
                child: GridView.count(
                  crossAxisCount: 2, shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.4,
                  mainAxisSpacing: 16, crossAxisSpacing: 16,
                  children: [
                    _Tile(icon: Icons.thermostat, label: 'Cảm giác',
                        value: '${weather.feelsLike.toStringAsFixed(1)}°C'),
                    _Tile(icon: Icons.water_drop, label: 'Độ ẩm',
                        value: '${weather.humidity}%'),
                    _Tile(icon: Icons.air, label: 'Sức gió',
                        value: '${weather.windSpeed.toStringAsFixed(2)} m/s'),
                    _Tile(icon: Icons.compress, label: 'Áp suất',
                        value: '${weather.pressure} hPa'),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Tile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(icon, color: Colors.white70, size: 22),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 15,
          fontWeight: FontWeight.bold)),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ]);
  }
}