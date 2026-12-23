import 'package:material_ui/material_ui.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _controller = TextEditingController(text: 'Islamabad');
  final _service = WeatherService();

  Weather? _weather;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchWeather('Islamabad');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fetchWeather(String city) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final result = await _service.fetchWeather(city);
      if (!mounted) return;
      setState(() => _weather = result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _weather = null;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  (String, IconData) _mapWeatherCode(int code) {
    if (code == 0) return ('Clear sky', Icons.wb_sunny);
    if (code <= 3) return ('Partly cloudy', Icons.cloud);
    if (code == 45 || code == 48) return ('Foggy', Icons.foggy);
    if (code >= 51 && code <= 67) return ('Rainy', Icons.grain);
    if (code >= 71 && code <= 77) return ('Snowy', Icons.ac_unit);
    if (code >= 80 && code <= 82) return ('Rain showers', Icons.umbrella);
    if (code >= 95) return ('Thunderstorm', Icons.thunderstorm);
    return ('Unknown', Icons.cloud_queue);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Weather'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _fetchWeather,
                    decoration: const InputDecoration(
                      hintText: 'Enter city name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _fetchWeather(_controller.text),
                  icon: const Icon(Icons.search),
                  tooltip: 'Search',
                ),
              ],
            ),
            const SizedBox(height: 32),
            Expanded(
              child: Center(
                child: _buildContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const CircularProgressIndicator();
    }

    if (_error != null) {
      return Text(
        _error!,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 16),
      );
    }

    final weather = _weather;
    if (weather == null) return const SizedBox.shrink();

    final (condition, icon) = _mapWeatherCode(weather.weatherCode);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 72, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12),
        Text(weather.city, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          '${weather.temperature.toStringAsFixed(1)} °C',
          style: Theme.of(context).textTheme.displayMedium,
        ),
        Text(condition, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _InfoTile(label: 'Humidity', value: '${weather.humidity}%'),
            const SizedBox(width: 32),
            _InfoTile(
              label: 'Wind',
              value: '${weather.windSpeed.toStringAsFixed(1)} km/h',
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: Theme.of(context).textTheme.titleLarge),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
