import 'dart:convert';  // for json stuff
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;  // for calling api

void main() {
  runApp(const NepalCurrencyConverter());
}

class NepalCurrencyConverter extends StatefulWidget {
  const NepalCurrencyConverter({super.key});

  @override
  State<NepalCurrencyConverter> createState() => _NepalCurrencyConverterState();
}

class _NepalCurrencyConverterState extends State<NepalCurrencyConverter> {
  bool darkTheme = false;  // for dark/light mode

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Nepal Currency Converter",
      debugShowCheckedModeBanner: false,  // remove debug banner
      themeMode: darkTheme ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        primarySwatch: Colors.green,  // main color
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
          primary: Colors.green,
          background: Colors.white,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
          primary: Colors.green,
        ),
        useMaterial3: true,
      ),
      home: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text("Nepal Currency Converter"),
          centerTitle: true,
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 2,
          actions: [
            IconButton(
              icon: Icon(
                darkTheme ? Icons.nightlight_round : Icons.wb_sunny_outlined,
                size: 26,
                color: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  darkTheme = !darkTheme;  // toggle theme
                });
              },
            ),
          ],
        ),
        body: const CurrencyLayout(),
      ),
    );
  }
}

class CurrencyLayout extends StatefulWidget {
  const CurrencyLayout({super.key});

  @override
  State<CurrencyLayout> createState() => _CurrencyLayoutState();
}

class _CurrencyLayoutState extends State<CurrencyLayout> {
  final TextEditingController amountController = TextEditingController();  // for text input

  String from = "NPR";  // starting currency
  String to = "USD";
  double? result;
  String? errorMessage;
  bool isLoading = false;
  double exchangeRate = 0.0;

  // only these 4
  final List<String> currencies = ["NPR", "USD", "INR", "AUD"];

  // helper function to get $ symbol
  String getCurrencySymbol(String currency) {
    switch (currency) {
      case "USD":
        return "\$";
      case "INR":
        return "₹";
      case "NPR":
        return "Rs";  // nepali rupee
      case "AUD":
        return "A\$";
      default:
        return "";
    }
  }

  // get flag emoji
  String getCountryFlag(String currency) {
    switch (currency) {
      case "NPR":
        return "🇳🇵";
      case "USD":
        return "🇺🇸";
      case "INR":
        return "🇮🇳";
      case "AUD":
        return "🇦🇺";
      default:
        return "";
    }
  }

  String getCountryName(String currency) {
    switch (currency) {
      case "NPR":
        return "Nepal";
      case "USD":
        return "United States";
      case "INR":
        return "India";
      case "AUD":
        return "Australia";
      default:
        return "";
    }
  }

  // main conversion function
  Future<void> convertCurrency() async {
    double amount = double.tryParse(amountController.text.trim()) ?? -1;  // try to parse number

    if (amount <= 0) {
      setState(() {
        result = null;
        errorMessage = "Please enter a valid amount.";
      });
      return;  // exit if bad input
    }

    setState(() {
      isLoading = true;  // show loading
      errorMessage = null;
    });

    try {
      // call the api
      final url = Uri.parse("https://open.er-api.com/v6/latest/$from");
      final response = await http.get(url);
      final data = jsonDecode(response.body);  // parse json

      if (data["result"] == "success") {
        double rate = (data["rates"][to] as num).toDouble();
        setState(() {
          exchangeRate = rate;
          result = amount * rate;  // actual calculation
        });
      } else {
        setState(() {
          errorMessage = "Failed to get live exchange rates.";
        });
      }
    } catch (e) {
      // network error probably
      setState(() {
        errorMessage = "Network error. Please check your internet connection.";
      });
    }

    setState(() {
      isLoading = false;  // hide loading
    });
  }

  // swap the from and to
  void swapCurrencies() {
    setState(() {
      final temp = from;
      from = to;
      to = temp;
      result = null;  // clear old result
    });
  }

  // clear everything
  void clearAll() {
    setState(() {
      amountController.clear();
      result = null;
      errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // amount input card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Icon(Icons.attach_money, color: Colors.green[600]),
                      const SizedBox(width: 10),
                      const Text(
                        "Enter Amount",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),  // number keyboard
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Colors.green[500]!),
                      ),
                      hintText: "e.g., 1000",
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.clear, color: Colors.grey),
                        onPressed: clearAll,  // clear button
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // currency selection
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // from currency
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Text(
                          getCountryFlag(from),  // show flag
                          style: const TextStyle(fontSize: 30),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "From Currency",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                "${getCountryName(from)} ($from)",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.green[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_upward, color: Colors.green[700]),
                      ],
                    ),
                  ),

                  const SizedBox(height: 15),

                  // swap button
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: Colors.green[200]!),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        icon: Icon(Icons.swap_vert, color: Colors.green[700], size: 30),
                        onPressed: swapCurrencies,  // swap function
                        tooltip: "Swap currencies",
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // to currency
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Text(
                          getCountryFlag(to),
                          style: const TextStyle(fontSize: 30),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "To Currency",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                "${getCountryName(to)} ($to)",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue[800],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_downward, color: Colors.blue[700]),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // dropdowns to change currency
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Change From:",
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: DropdownButton<String>(
                                value: from,
                                isExpanded: true,
                                underline: const SizedBox(),
                                icon: const Icon(Icons.expand_more, color: Colors.green),
                                items: currencies.map((currency) {
                                  return DropdownMenuItem(
                                    value: currency,
                                    child: Row(
                                      children: [
                                        Text(
                                          getCountryFlag(currency),
                                          style: const TextStyle(fontSize: 20),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          currency,
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() => from = value!);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 15),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Change To:",
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: DropdownButton<String>(
                                value: to,
                                isExpanded: true,
                                underline: const SizedBox(),
                                icon: const Icon(Icons.expand_more, color: Colors.green),
                                items: currencies.map((currency) {
                                  return DropdownMenuItem(
                                    value: currency,
                                    child: Row(
                                      children: [
                                        Text(
                                          getCountryFlag(currency),
                                          style: const TextStyle(fontSize: 20),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          currency,
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() => to = value!);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // show current exchange rate if available
                  if (exchangeRate > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: Text(
                        "Exchange Rate: 1 $from ${getCountryFlag(from)} = ${exchangeRate.toStringAsFixed(4)} $to ${getCountryFlag(to)}",
                        style: TextStyle(
                          color: Colors.green[700],
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          // convert button
          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: isLoading ? null : convertCurrency,  // disable when loading
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
                shadowColor: Colors.green.withOpacity(0.3),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.currency_exchange),
                        SizedBox(width: 10),
                        Text(
                          "CONVERT CURRENCY",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 20),

          // error message display
          if (errorMessage != null)
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red[100]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),

          // result display
          if (result != null)
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green[100]!),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    children: [
                      Text(
                        "💰 Conversion Result",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.green[800],
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      
                      // from amount with flag
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              getCountryFlag(from),
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              getCurrencySymbol(from),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              amountController.text.trim(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.green[100],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                from,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[800],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // arrow
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(height: 2, width: 30, color: Colors.grey[400]),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Icon(Icons.arrow_forward, color: Colors.green[700], size: 28),
                          ),
                          Container(height: 2, width: 30, color: Colors.grey[400]),
                        ],
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // to amount with flag
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              getCountryFlag(to),
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              getCurrencySymbol(to),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[800],
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              result!.toStringAsFixed(2),  // format to 2 decimals
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[800],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.blue[100],
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                to,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[800],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 15),
                      
                      // show the rate used
                      Text(
                        "Rate: 1 $from ${getCountryFlag(from)} = ${exchangeRate.toStringAsFixed(4)} $to ${getCountryFlag(to)}",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // footer info
          Padding(
            padding: const EdgeInsets.only(top: 20, bottom: 10),
            child: Column(
              children: [
                Text(
                  "Live exchange rates provided by open.er-api.com",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  children: [
                    Text("🇳🇵 NPR", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    Text("•", style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                    Text("🇺🇸 USD", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    Text("•", style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                    Text("🇮🇳 INR", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    Text("•", style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                    Text("🇦🇺 AUD", style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}