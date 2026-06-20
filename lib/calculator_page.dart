import 'package:flutter/material.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _displayText = "0";
  double? _firstOperand;
  String? _operator;
  bool _shouldResetDisplay = false;

  void _onPressed(String text) {
    setState(() {
      if (text == "C") {
        _displayText = "0";
        _firstOperand = null;
        _operator = null;
        _shouldResetDisplay = false;
      } else if (text == "=") {
        if (_firstOperand != null && _operator != null) {
          double secondOperand = double.tryParse(_displayText) ?? 0.0;
          double result = 0.0;
          switch (_operator) {
            case "+":
              result = _firstOperand! + secondOperand;
              break;
            case "-":
              result = _firstOperand! - secondOperand;
              break;
            case "x":
              result = _firstOperand! * secondOperand;
              break;
            case "÷":
              if (secondOperand != 0.0) {
                result = _firstOperand! / secondOperand;
              } else {
                _displayText = "Error";
                _firstOperand = null;
                _operator = null;
                _shouldResetDisplay = true;
                return;
              }
              break;
          }
          _displayText = (result == result.toInt())
              ? result.toInt().toString()
              : result.toString();
          _firstOperand = null;
          _operator = null;
          _shouldResetDisplay = true;
        }
      } else if (["+", "-", "x", "÷"].contains(text)) {
        if (_firstOperand != null &&
            _operator != null &&
            !_shouldResetDisplay) {
          double secondOperand = double.tryParse(_displayText) ?? 0.0;
          double result = 0.0;
          switch (_operator) {
            case "+":
              result = _firstOperand! + secondOperand;
              break;
            case "-":
              result = _firstOperand! - secondOperand;
              break;
            case "x":
              result = _firstOperand! * secondOperand;
              break;
            case "÷":
              result = (secondOperand != 0.0)
                  ? _firstOperand! / secondOperand
                  : 0.0;
              break;
          }
          _firstOperand = result;
          _displayText = (result == result.toInt())
              ? result.toInt().toString()
              : result.toString();
        } else {
          _firstOperand = double.tryParse(_displayText) ?? 0.0;
        }
        _operator = text;
        _shouldResetDisplay = true;
      } else {
        if (_shouldResetDisplay ||
            _displayText == "0" ||
            _displayText == "Error") {
          _displayText = text;
          _shouldResetDisplay = false;
        } else {
          _displayText += text;
        }
      }
    });
  }

  Color _getButtonTextColor(String text) {
    if (text == "=" || text == "C") return Colors.white;
    if (["+", "-", "x", "÷"].contains(text)) return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  Color _getButtonBgColor(String text) {
    if (text == "C") return Colors.redAccent.withOpacity(0.8);
    if (text == "=") return Colors.blueAccent.withOpacity(0.8);
    return const Color(0xFF161E30);
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      '7',
      '8',
      '9',
      '÷',
      '4',
      '5',
      '6',
      'x',
      '1',
      '2',
      '3',
      '-',
      'C',
      '0',
      '=',
      '+',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Calculator",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: const Color(0xFF111827),
                // ফিক্সড: border এর পরিবর্তে side ব্যবহার করা হয়েছে
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Colors.white12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(
                          vertical: 20,
                          horizontal: 10,
                        ),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161E30),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _displayText,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(
                        height: 400,
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 4,
                                crossAxisSpacing: 12.0,
                                mainAxisSpacing: 12.0,
                              ),
                          itemCount: buttons.length,
                          itemBuilder: (context, index) {
                            final text = buttons[index];
                            return InkWell(
                              onTap: () => _onPressed(text),
                              borderRadius: BorderRadius.circular(50),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _getButtonBgColor(text),
                                  borderRadius: BorderRadius.circular(50),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: Center(
                                  child: Text(
                                    text,
                                    style: TextStyle(
                                      color: _getButtonTextColor(text),
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                "Basic Operations: +, -, x, ÷",
                style: TextStyle(color: Colors.white38, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
