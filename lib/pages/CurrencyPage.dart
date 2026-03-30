import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> {
  Map<String, dynamic>? _rates;
  String? _lastUpdatedDate;
  bool _isLoading = true;
  String _errorMessage = '';
  final String _baseCurrency = 'MYR';

  // For Conversion
  final TextEditingController _amountController = TextEditingController(text: '1.0');
  String _targetCurrency = 'USD';
  double _convertedValue = 0.0;

  final Map<String, String> _currencyNames = {
    "AUD": "Australian Dollar",
    "BGN": "Bulgarian Lev",
    "BRL": "Brazilian Real",
    "CAD": "Canadian Dollar",
    "CHF": "Swiss Franc",
    "CNY": "Chinese Yuan",
    "CZK": "Czech Koruna",
    "DKK": "Danish Krone",
    "EUR": "Euro",
    "GBP": "British Pound",
    "HKD": "Hong Kong Dollar",
    "HUF": "Hungarian Forint",
    "IDR": "Indonesian Rupiah",
    "ILS": "Israeli New Sheqel",
    "INR": "Indian Rupee",
    "ISK": "Icelandic Krona",
    "JPY": "Japanese Yen",
    "KRW": "South Korean Won",
    "MXN": "Mexican Peso",
    "MYR": "Malaysian Ringgit",
    "NOK": "Norwegian Krone",
    "NZD": "New Zealand Dollar",
    "PHP": "Philippine Peso",
    "PLN": "Polish Zloty",
    "RON": "Romanian Leu",
    "SEK": "Swedish Krona",
    "SGD": "Singapore Dollar",
    "THB": "Thai Baht",
    "TRY": "Turkish Lira",
    "USD": "United States Dollar",
    "ZAR": "South African Rand"
  };

  @override
  void initState() {
    super.initState();
    _fetchRates();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _fetchRates() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final response = await http.get(Uri.parse('https://api.frankfurter.dev/v1/latest?base=$_baseCurrency'));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _rates = data['rates'];
          _lastUpdatedDate = data['date'];
          _isLoading = false;
          _calculateConversion();
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load rates. Status code: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  void _calculateConversion() {
    if (_rates == null || _rates![_targetCurrency] == null) return;
    double? amount = double.tryParse(_amountController.text);
    if (amount != null) {
      setState(() {
        _convertedValue = amount * _rates![_targetCurrency].toDouble();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Currency Rates', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchRates,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage.isNotEmpty
              ? Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red)))
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // Conversion Section
                      Card(
                        margin: const EdgeInsets.all(16),
                        elevation: 4,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Currency Converter',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextField(
                                      controller: _amountController,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Amount ($_baseCurrency)',
                                        border: const OutlineInputBorder(),
                                        prefixText: 'RM ',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 1,
                                    child: DropdownButtonFormField<String>(
                                      value: _targetCurrency,
                                      decoration: const InputDecoration(
                                        labelText: 'To',
                                        border: OutlineInputBorder(),
                                      ),
                                      items: _rates?.keys.map((String key) {
                                        return DropdownMenuItem<String>(
                                          value: key,
                                          child: Text(key),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          _targetCurrency = value!;
                                          _calculateConversion();
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Result: ${_convertedValue.toStringAsFixed(2)} $_targetCurrency',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.indigo,
                                      ),
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: _calculateConversion,
                                    icon: const Icon(Icons.sync_alt),
                                    label: const Text('Convert'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.indigo,
                                      foregroundColor: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Info Section
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: isDark ? Colors.indigo.shade900 : Colors.indigo.shade50,
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.info_outline, size: 16),
                                const SizedBox(width: 8),
                                Text('Base Currency: 1 $_baseCurrency', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            if (_lastUpdatedDate != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  'Last Updated: $_lastUpdatedDate',
                                  style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.black54),
                                ),
                              ),
                          ],
                        ), 
                      ),

                      // Rates List
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _rates?.length ?? 0,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          String currencyCode = _rates!.keys.elementAt(index);
                          double rate = _rates![currencyCode].toDouble();
                          String fullName = _currencyNames[currencyCode] ?? "";
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.indigo,
                              child: Text(currencyCode[0], style: const TextStyle(color: Colors.white)),
                            ),
                            title: Row(
                              children: [
                                Text(currencyCode, style: const TextStyle(fontWeight: FontWeight.bold)),
                                if (fullName.isNotEmpty)
                                  Text(' - $fullName', style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.normal)),
                              ],
                            ),
                            subtitle: Text('1 $_baseCurrency = $rate $currencyCode'),
                            trailing: Text(
                              rate.toStringAsFixed(4),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
    );
  }
}
