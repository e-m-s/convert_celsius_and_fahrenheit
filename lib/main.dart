import 'dart:io';
import 'package:flutter/material.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {

    return const MaterialApp(
      home: CelsiusAndFahrenheitMainPage(title: 'Převod teploty'),
    );
  }
}

class CelsiusAndFahrenheitMainPage extends StatefulWidget {
  const CelsiusAndFahrenheitMainPage({super.key, required this.title});

  final String title;

  @override
  State<CelsiusAndFahrenheitMainPage> createState() => _CelsiusMainPageState();
}

enum ConversionMode { fahrenheitToCelsius, celsiusToFahrenheit }

class _CelsiusMainPageState extends State<CelsiusAndFahrenheitMainPage> {
  ConversionMode _mode = ConversionMode.celsiusToFahrenheit;

  final TextEditingController _inputValueController = TextEditingController();
  final TextEditingController _outputValueController = TextEditingController();

  static const double _fahrenheitToCelsiusMultiplier = 5/9;
  static const double _freezingPointF = 32.0;

  void _convertTemperature() {
    setState(
      () {
        double input = 0;
        try {
          input = double.parse(_inputValueController.text.trim());
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Zadej platné číslo!${Platform.lineTerminator}$e')));
          return;
        }
        final double output;
        if (_mode == ConversionMode.celsiusToFahrenheit) {
          output = input / _fahrenheitToCelsiusMultiplier + _freezingPointF;
        } else {
          output = (input - _freezingPointF) * _fahrenheitToCelsiusMultiplier;
        }
        _outputValueController.text = output.toStringAsFixed(4); 
      }
    );

  }

  @override
  void dispose() {
    _inputValueController.dispose();
    _outputValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFtoC = _mode == ConversionMode.fahrenheitToCelsius;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.grey,
        title: Text(widget.title),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ToggleButtons(
                isSelected: [isFtoC, !isFtoC],
                onPressed: (index) {
                  setState(() {
                    _mode = index == 0
                        ? ConversionMode.fahrenheitToCelsius
                        : ConversionMode.celsiusToFahrenheit;
                    // switch contents of textfields:
                    final inVal = _inputValueController.value;
                    _inputValueController.value = _outputValueController.value;
                    _outputValueController.value = inVal;
                  });
                },
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text('°F → °C'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text('°C → °F'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _inputValueController,
                decoration: InputDecoration(
                  labelText: 'Teplota ve stupních ${isFtoC?"Fahrenheita":"Celsia"}',
                  hintText: 'Zadej teplotu jako desetinné číslo',
                ),
                keyboardType: TextInputType.number,
                onSubmitted: (_) => _convertTemperature(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _outputValueController,
                decoration: InputDecoration(
                  labelText: 'Teplota ve stupních ${(!isFtoC)?"Fahrenheita":"Celsia"}',
                  hintText: 'Zadej teplotu jako desetinné číslo',
                ),
                keyboardType: TextInputType.number,
                readOnly: true,
                enabled: true,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _convertTemperature,
                child: const Text('Přepočti'),
              )
            ],
          ),
        ),
        )
      );
  }
}
