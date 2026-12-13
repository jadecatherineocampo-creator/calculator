import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101114),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _expression = '';
  double? _storedValue;
  String? _pendingOperator;
  bool _isNewEntry = true;

  void _press(String key) {
    setState(() {
      if (key == 'AC') {
        _clear();
      } else if (key == 'DEL') {
        _delete();
      } else if (key == '+/-') {
        _toggleSign();
      } else if (key == '%') {
        _percent();
      } else if (key == '.') {
        _decimal();
      } else if (key == '=') {
        _calculate();
      } else if (_isOperator(key)) {
        _selectOperator(key);
      } else {
        _inputDigit(key);
      }
    });
  }

  bool _isOperator(String key) => const {'÷', '×', '−', '+'}.contains(key);

  void _clear() {
    _display = '0';
    _expression = '';
    _storedValue = null;
    _pendingOperator = null;
    _isNewEntry = true;
  }

  void _delete() {
    if (_display == 'Error') {
      _clear();
      return;
    }
    if (_isNewEntry) return;
    _display = _display.length > 1 ? _display.substring(0, _display.length - 1) : '0';
    if (_display == '-') _display = '0';
    _isNewEntry = _display == '0';
  }

  void _toggleSign() {
    if (_display == 'Error' || _display == '0') return;
    _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
    _isNewEntry = false;
  }

  void _percent() {
    if (_display == 'Error') return;
    _display = _format(double.parse(_display) / 100);
    _isNewEntry = false;
  }

  void _decimal() {
    if (_display == 'Error') _clear();
    if (_isNewEntry) {
      _display = '0.';
      _isNewEntry = false;
    } else if (!_display.contains('.')) {
      _display = '$_display.';
    }
  }

  void _inputDigit(String digit) {
    if (_display == 'Error') _clear();
    if (_isNewEntry) {
      if (_pendingOperator == null) _expression = '';
      _display = digit;
      _isNewEntry = false;
    } else if (_display == '0') {
      _display = digit;
    } else {
      _display += digit;
    }
  }

  void _selectOperator(String operator) {
    if (_display == 'Error') return;
    if (_pendingOperator != null && !_isNewEntry) {
      _evaluate();
      if (_display == 'Error') return;
    }
    _storedValue = double.parse(_display);
    _pendingOperator = operator;
    _expression = '${_format(_storedValue!)} $operator';
    _isNewEntry = true;
  }

  void _calculate() {
    if (_pendingOperator == null || _isNewEntry) return;
    final left = _storedValue!;
    final right = double.parse(_display);
    _expression = '${_format(left)} $_pendingOperator ${_format(right)} =';
    _evaluate();
    _pendingOperator = null;
    _storedValue = null;
    _isNewEntry = true;
  }

  void _evaluate() {
    final left = _storedValue!;
    final right = double.parse(_display);
    final result = switch (_pendingOperator) {
      '+' => left + right,
      '−' => left - right,
      '×' => left * right,
      '÷' => right == 0 ? double.nan : left / right,
      _ => right,
    };
    if (!result.isFinite) {
      _display = 'Error';
      _expression = 'Cannot divide by zero';
      _pendingOperator = null;
      _storedValue = null;
      _isNewEntry = true;
      return;
    }
    _display = _format(result);
  }

  String _format(double value) {
    if (value == 0) return '0';
    final rounded = double.parse(value.toStringAsPrecision(10));
    if (rounded == rounded.truncateToDouble()) {
      final integer = rounded.toString();
      return integer.endsWith('.0')
          ? integer.substring(0, integer.length - 2)
          : integer;
    }
    return rounded.toString();
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      ['AC', 'DEL', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      ['+/-', '0', '.', '='],
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'CALCULATOR',
                  style: TextStyle(
                    color: Color(0xFF92949C),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _expression,
                      textAlign: TextAlign.right,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF92949C),
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FittedBox(
                      alignment: Alignment.centerRight,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _display,
                        key: const ValueKey('calculator-display'),
                        maxLines: 1,
                        style: const TextStyle(
                          color: Color(0xFFF4F4F5),
                          fontSize: 64,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    for (final row in buttons)
                      Expanded(
                        child: Row(
                          children: [
                            for (final key in row)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(5),
                                  child: _CalculatorButton(
                                    label: key,
                                    onPressed: () => _press(key),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isOperator = const {'÷', '×', '−', '+', '='}.contains(label);
    final isUtility = const {'AC', 'DEL', '%', '+/-'}.contains(label);
    final backgroundColor = isOperator
        ? const Color(0xFFB7F36B)
        : isUtility
        ? const Color(0xFF292B31)
        : const Color(0xFF1B1D22);
    final foregroundColor = isOperator
        ? const Color(0xFF171914)
        : isUtility
        ? const Color(0xFFD8D9DD)
        : const Color(0xFFF4F4F5);

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        key: ValueKey('calculator-key-$label'),
        borderRadius: BorderRadius.circular(22),
        onTap: onPressed,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: label.length > 2 ? 18 : 24,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
