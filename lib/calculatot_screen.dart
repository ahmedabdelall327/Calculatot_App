import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {

  // Buttons list
  List<String> symbols = [
    "Ac", "Del", "%", "/",
    "7", "8", "9", "*",
    "4", "5", "6", "+",
    "1", "2", "3", "-",
    ".", "0", "Ans", "=",
  ];

  String input = '';
  String output = '';
  String lastAnswer = '';
  bool resultShown = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),

      body: Column(
        children: [

          // Input display
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              alignment: Alignment.topLeft,
              child: Text(
                input,
                style: const TextStyle(
                  fontSize: 35,
                  color: Colors.white70,
                ),
              ),
            ),
          ),

          // Output display
          Expanded(
            flex: 1,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              alignment: Alignment.bottomRight,
              child: Text(
                output,
                style: const TextStyle(
                  fontSize: 45,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // Buttons grid
          Expanded(
            flex: 4,
            child: GridView.builder(
              itemCount: symbols.length,
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.1,
              ),

              itemBuilder: (context, index) {
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),

                    // ONLY ONE LINE HERE (clean)
                    onTap: () => handleButton(symbols[index]),

                    child: Container(
                      margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: myTextgroundColor(symbols[index]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 6,
                            offset: const Offset(2, 3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        symbols[index],
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: "+-*/%".contains(symbols[index]) ? 28 : 22,
                          fontWeight: "+-*/%".contains(symbols[index])
                              ? FontWeight.bold
                              : FontWeight.w600,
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
    );
  }

  // MAIN CONTROLLER (routes all button actions)
  void handleButton(String value) {
    if (value == "Ac") {
      clearAll();
    } else if (value == "Del") {
      deleteLast();
    } else if (value == "Ans") {
      useAnswer();
    } else if (value == "=") {
      calculateResult();
    } else if ("+-*/%".contains(value)) {
      addOperator(value);
    } else if (value == ".") {
      addDecimal();
    } else {
      addNumber(value);
    }
  }

  // Clear everything
  void clearAll() {
    setState(() {
      input = "";
      output = "";
      resultShown = false;
    });
  }

  // Delete last character
  void deleteLast() {
    setState(() {
      if (input.isNotEmpty) {
        input = input.substring(0, input.length - 1);
      }
    });
  }

  // Add numbers
  void addNumber(String value) {
    setState(() {
      if (resultShown) {
        input = value;
        resultShown = false;
      } else {
        input += value;
      }
    });
  }

  // Add operators
  void addOperator(String value) {
    if (input.isEmpty) return;

    if ("+-*/%".contains(input[input.length - 1])) return;

    setState(() {
      if (resultShown) resultShown = false;
      input += value;
    });
  }

  // Add decimal point
  void addDecimal() {
    String lastNumber = input.split(RegExp(r'[+\-*/%]')).last;

    if (!lastNumber.contains(".")) {
      setState(() {
        input += ".";
      });
    }
  }

  // Use last answer
  void useAnswer() {
    if (lastAnswer.isEmpty || lastAnswer == "Error") return;

    setState(() {
      if (resultShown) {
        input = lastAnswer;
        resultShown = false;
      } else {
        input += lastAnswer;
      }
    });
  }

  // Calculate result
  void calculateResult() {
    if (input.isEmpty) return;

    if (input.endsWith("+") ||
        input.endsWith("-") ||
        input.endsWith("*") ||
        input.endsWith("/")) return;

    try {
      GrammarParser parser = GrammarParser();

      String expression = input.replaceAllMapped(
        RegExp(r'(\d+(\.\d+)?)([\+\-])(\d+(\.\d+)?)%'),
        (m) => '(${m[1]}${m[3]}${m[1]}*${m[4]}/100)',
      );

      expression = expression.replaceAllMapped(
        RegExp(r'(\d+(\.\d+)?)%'),
        (m) => '(${m[1]}/100)',
      );

      Expression exp = parser.parse(expression);
      double eval = RealEvaluator().evaluate(exp).toDouble();

      setState(() {
        if (eval.isInfinite || eval.isNaN) {
          output = "Error";
          input = "";
          resultShown = false;
        } else {
          output = eval % 1 == 0
              ? eval.toInt().toString()
              : eval.toString();

          lastAnswer = output;
          input = output;
          resultShown = true;
        }
      });
    } catch (e) {
      setState(() {
        output = "Error";
        input = "";
        resultShown = false;
      });
    }
  }

  // Button colors
Color myTextgroundColor(String x) {

  // Operators list
  const operators = ["%", "/", "+", "-", "=", "*"];

  if (x == "Ac") {
    return const Color(0xFF093C5D);

  } else if (x == "Del") {
    return const Color(0xffD92243);

  } else if (operators.contains(x)) {
    return const Color(0xFF093C5D);

  } else {
    return const Color(0xff3B7597);
  }
}
}
