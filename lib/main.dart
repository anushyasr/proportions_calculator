import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitDown,
    DeviceOrientation.portraitUp,
  ]).then((_) {
    runApp(const ProportionsCalculator());
  });
}

void removeFocus(BuildContext context) {
  FocusScopeNode currentFocus = FocusScope.of(context);
  if (!currentFocus.hasPrimaryFocus) {
    currentFocus.focusedChild?.unfocus();
  }
}

class ProportionsCalculator extends StatelessWidget {
  const ProportionsCalculator({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Proportions Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.redAccent,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomePage(title: 'Proportions Calculator'),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});
  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double _margin = 10.0;
  var _pattern = RegExp(r'\d+(\.\d*)?');

  double _result = 0;
  String _errorMessage = '';

  var _aText = TextEditingController();
  var _bText = TextEditingController();
  var _cText = TextEditingController();
  var _dText = TextEditingController();

  double _a = 0;
  double _b = 0;
  double _c = 0;
  double _d = 0;

  void handleAChange(String value) {
    setState(() {
      this._a = this._getDoubleValue(value);
    });
  }

  void handleBChange(String value) {
    setState(() {
      this._b = this._getDoubleValue(value);
    });
  }

  void handleCChange(String value) {
    setState(() {
      this._c = this._getDoubleValue(value);
    });
  }

  void handleDChange(String value) {
    setState(() {
      this._d = this._getDoubleValue(value);
    });
  }

  double _getDoubleValue(String value) {
    return value == '' ? 0 : double.parse(value);
  }

  void _calculate() {
    removeFocus(context);
    if (validate()) {
      setState(() {
        if (_a == 0) {
          this._result = _b * _c / _d;
        } else if (_b == 0) {
          this._result = _a * _d / _c;
        } else if (_c == 0) {
          this._result = _a * _d / _b;
        } else {
          this._result = _b * _c / _a;
        }
        this._errorMessage = '';
      });
    } else {
      setState(() {
        this._errorMessage =
            'Please enter any 3 values to determine the output';
      });
    }
  }

  bool validate() {
    return [_a, _b, _c, _d].where((item) => item > 0).toList().length == 3;
  }

  void _reset() {
    removeFocus(context);
    setState(() {
      this._aText.clear();
      this._bText.clear();
      this._cText.clear();
      this._dText.clear();
      this._result = 0;
      this._errorMessage = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => removeFocus(context),
      child: Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Color.fromRGBO(0xf2, 0xf4, 0xc6, 1),
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Container(
        margin: EdgeInsets.all(_margin),
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Container(
              margin: EdgeInsets.symmetric(vertical: 30.0),
              child: Text('A : B = C : D',
                  style: TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.w600,
                    color: Color.fromRGBO(0x66, 0x66, 0x66, 1),
                  ))),
          Container(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 150.0,
                  margin: EdgeInsets.symmetric(horizontal: _margin),
                  child: TextField(
                    controller: _aText,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                        labelText: 'A',
                        border: OutlineInputBorder(
                          borderSide: BorderSide(width: 2.0),
                        )),
                    onChanged: this.handleAChange,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(_pattern),
                    ],
                  ),
                ),
                Container(
                  width: 150.0,
                  margin: EdgeInsets.symmetric(horizontal: _margin),
                  child: TextField(
                    controller: _bText,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                        labelText: 'B',
                        border: OutlineInputBorder(
                          borderSide: BorderSide(width: 2.0),
                        )),
                    onChanged: this.handleBChange,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(_pattern),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 30.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 150.0,
                  margin: EdgeInsets.symmetric(horizontal: _margin),
                  child: TextField(
                    controller: _cText,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                        labelText: 'C',
                        border: OutlineInputBorder(
                          borderSide: BorderSide(width: 2.0),
                        )),
                    onChanged: this.handleCChange,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(_pattern),
                    ],
                  ),
                ),
                Container(
                  width: 150.0,
                  margin: EdgeInsets.symmetric(horizontal: _margin),
                  child: TextField(
                    controller: _dText,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                        labelText: 'D',
                        border: OutlineInputBorder(
                          borderSide: BorderSide(width: 2.0),
                        )),
                    onChanged: this.handleDChange,
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(_pattern),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 150.0,
                  margin: EdgeInsets.symmetric(horizontal: _margin),
                  child: ElevatedButton(
                    onPressed: _calculate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: EdgeInsets.symmetric(vertical: 15.0),
                    ),
                    child: Text(
                      'Calculate',
                      style: TextStyle(
                        fontSize: 16.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 150.0,
                  margin: EdgeInsets.symmetric(horizontal: _margin),
                  child: ElevatedButton(
                    onPressed: _reset,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      padding: EdgeInsets.symmetric(vertical: 15.0),
                    ),
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 16.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: this._errorMessage == ''
                ? EdgeInsets.symmetric(vertical: 0)
                : EdgeInsets.only(
                    top: 30.0,
                    left: 20.0,
                  ),
            alignment: Alignment.center,
            child: Text(this._errorMessage,
                style: TextStyle(
                  fontSize: 16.0,
                  color: Colors.red,
                )),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 30.0),
            child: Text('Result',
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  color: Color.fromRGBO(0x66, 0x66, 0x66, 1),
                )),
          ),
          Container(
            child: Text('$_result',
                style: TextStyle(
                  fontSize: 30.0,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepOrange,
                )),
          ),
        ]),
      ),
      ),
    );
  }
}
