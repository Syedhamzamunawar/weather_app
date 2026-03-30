import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather App',
      theme: ThemeData(useMaterial3: true),
      home: WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final String apiKey = '57a3452b4d36674dcd0f5d1456ba7fc8';
  final TextEditingController _controller = TextEditingController();

  String city = '';
  String temperature = '';
  String description = '';
  String humidity = '';
  String windSpeed = '';
  bool isLoading = false;
  bool hasError = false;

  Future<void> fetchWeather(String cityName) async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final url = Uri.parse(
          'https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=metric');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          city = data['name'];
          temperature = '${data['main']['temp'].round()}°C';
          description = data['weather'][0]['description'];
          humidity = '${data['main']['humidity']}%';
          windSpeed = '${data['wind']['speed']} m/s';
          isLoading = false;
        });
      } else {
        setState(() {
          hasError = true;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  IconData getWeatherIcon(String desc) {
    if (desc.contains('rain')) return Icons.umbrella;
    if (desc.contains('cloud')) return Icons.cloud;
    if (desc.contains('clear')) return Icons.wb_sunny;
    if (desc.contains('snow')) return Icons.ac_unit;
    if (desc.contains('thunder')) return Icons.flash_on;
    return Icons.wb_sunny;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1a237e), Color(0xFF42a5f5)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Weather App',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold)),
                SizedBox(height: 20),

                // Search Bar
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'City name likho...',
                          hintStyle: TextStyle(color: Colors.white60),
                          filled: true,
                          fillColor: Colors.white24,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.search, color: Colors.white),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => fetchWeather(_controller.text.trim()),
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(Icons.arrow_forward, color: Colors.blue),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 40),

                // Weather Info
                if (isLoading)
                  CircularProgressIndicator(color: Colors.white)
                else if (hasError)
                  Column(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red, size: 60),
                      SizedBox(height: 10),
                      Text('City nahi mila! Dobara try karo',
                          style: TextStyle(color: Colors.white, fontSize: 16)),
                    ],
                  )
                else if (temperature.isNotEmpty)
                  Column(
                    children: [
                      Icon(getWeatherIcon(description),
                          size: 100, color: Colors.white),
                      SizedBox(height: 10),
                      Text(city,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold)),
                      Text(temperature,
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 64,
                              fontWeight: FontWeight.w200)),
                      Text(description.toUpperCase(),
                          style:
                              TextStyle(color: Colors.white70, fontSize: 16)),
                      SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _infoCard(Icons.water_drop, humidity, 'Humidity'),
                          _infoCard(Icons.air, windSpeed, 'Wind'),
                        ],
                      ),
                    ],
                  )
                else
                  Column(
                    children: [
                      Icon(Icons.wb_sunny, size: 80, color: Colors.white54),
                      SizedBox(height: 16),
                      Text('Koi bhi city search karo!',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 18)),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String value, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          SizedBox(height: 6),
          Text(value,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}