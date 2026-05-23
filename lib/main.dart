import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CountryScreen(),
    );
  }
}

class CountryScreen extends StatefulWidget {
  const CountryScreen({super.key});

  @override
  State<CountryScreen> createState() => _CountryScreenState();
}

class _CountryScreenState extends State<CountryScreen> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> _countries = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // פונקציה לבקשת הנתונים מהשרת של המדינות
  Future<void> fetchCountry() async {
    final word = _controller.text.trim();
    if (word.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _countries = [];
    });

    final url = Uri.parse('https://restcountries.com/v3.1/name/$word'); 
    
    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        setState(() {
          _countries = json.decode(response.body);
          _isLoading = false;
        });
      } else if (response.statusCode == 404) {
         setState(() {
          _errorMessage = 'מדינה לא נמצאה. נסי שם באנגלית (למשל: Israel)';
          _isLoading = false;
        });
      } else {
         setState(() {
          _errorMessage = 'שגיאת שרת: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'שגיאת תקשורת. ודאי שיש חיבור לאינטרנט או שהכתובת אינה חסומה.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('חיפוש מדינות'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'הקלידי שם מדינה באנגלית (למשל: France)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: fetchCountry,
              child: const Text('חפשי מידע'),
            ),
            const SizedBox(height: 20),
            if (_isLoading) const CircularProgressIndicator(),
            if (_errorMessage.isNotEmpty) Text(_errorMessage, style: const TextStyle(color: Colors.red)),
            Expanded(
              child: ListView.builder(
                itemCount: _countries.length,
                itemBuilder: (context, index) {
                  final country = _countries[index];
                  return Card(
                    child: ListTile(
                      leading: country['flags'] != null && country['flags']['png'] != null
                          ? Image.network(country['flags']['png'], width: 50, fit: BoxFit.cover)
                          : const Icon(Icons.flag),
                      title: Text(country['name']['common'] ?? 'לא ידוע'),
                      subtitle: Text('עיר בירה: ${country['capital']?[0] ?? 'לא ידוע'}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}