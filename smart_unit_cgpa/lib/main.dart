import 'package:flutter/material.dart';

void main() {
  runApp(const SmartCalculatorApp());
}

class SmartCalculatorApp extends StatelessWidget {
  const SmartCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Unit & CGPA Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const CalculatorHome(),
    );
  }
}

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key});

  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Unit & CGPA Calculator'),
        centerTitle: true,
        bottom: TabBar(
          controller: tabController,
          tabs: const [
            Tab(icon: Icon(Icons.swap_horiz), text: 'Unit Converter'),
            Tab(icon: Icon(Icons.school), text: 'CGPA Calculator'),
          ],
        ),
      ),
      body: TabBarView(
        controller: tabController,
        children: const [UnitConverterScreen(), CGPACalculatorScreen()],
      ),
    );
  }
}

// UNIT CONVERTER

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final TextEditingController inputController = TextEditingController();

  String category = 'Temperature';
  String fromUnit = 'Celsius';
  String toUnit = 'Fahrenheit';
  String result = '';

  final Map<String, List<String>> units = {
    'Temperature': ['Celsius', 'Fahrenheit', 'Kelvin'],
    'Length': ['Meter', 'Kilometer', 'Centimeter'],
    'Weight': ['Kilogram', 'Gram', 'Pound'],
  };

  void changeCategory(String newCategory) {
    setState(() {
      category = newCategory;
      fromUnit = units[category]![0];
      toUnit = units[category]![1];
      result = '';
    });
  }

  double convertTemperature(double value) {
    double celsius;

    if (fromUnit == 'Celsius') {
      celsius = value;
    } else if (fromUnit == 'Fahrenheit') {
      celsius = (value - 32) * 5 / 9;
    } else {
      celsius = value - 273.15;
    }

    if (toUnit == 'Celsius') {
      return celsius;
    } else if (toUnit == 'Fahrenheit') {
      return celsius * 9 / 5 + 32;
    } else {
      return celsius + 273.15;
    }
  }

  double convertLength(double value) {
    double meters;

    if (fromUnit == 'Meter') {
      meters = value;
    } else if (fromUnit == 'Kilometer') {
      meters = value * 1000;
    } else {
      meters = value / 100;
    }

    if (toUnit == 'Meter') {
      return meters;
    } else if (toUnit == 'Kilometer') {
      return meters / 1000;
    } else {
      return meters * 100;
    }
  }

  double convertWeight(double value) {
    double kilograms;

    if (fromUnit == 'Kilogram') {
      kilograms = value;
    } else if (fromUnit == 'Gram') {
      kilograms = value / 1000;
    } else {
      kilograms = value / 2.20462;
    }

    if (toUnit == 'Kilogram') {
      return kilograms;
    } else if (toUnit == 'Gram') {
      return kilograms * 1000;
    } else {
      return kilograms * 2.20462;
    }
  }

  void calculateConversion() {
    final value = double.tryParse(inputController.text);

    if (value == null) {
      setState(() {
        result = 'Please enter a valid number.';
      });
      return;
    }

    if (category == 'Temperature' && fromUnit == 'Kelvin' && value < 0) {
      setState(() {
        result = 'Kelvin cannot be below zero.';
      });
      return;
    }

    double converted;

    if (category == 'Temperature') {
      converted = convertTemperature(value);
    } else if (category == 'Length') {
      converted = convertLength(value);
    } else {
      converted = convertWeight(value);
    }

    setState(() {
      result =
          '${value.toStringAsFixed(2)} $fromUnit = '
          '${converted.toStringAsFixed(2)} $toUnit';
    });
  }

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.swap_horiz, size: 65, color: Colors.teal),
          const Text(
            'Unit Converter',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(
              labelText: 'Conversion Category',
              border: OutlineInputBorder(),
            ),
            items: units.keys.map((item) {
              return DropdownMenuItem(value: item, child: Text(item));
            }).toList(),
            onChanged: (value) {
              if (value != null) changeCategory(value);
            },
          ),
          const SizedBox(height: 20),
          TextField(
            controller: inputController,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
              signed: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Enter Value',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            initialValue: fromUnit,
            decoration: const InputDecoration(
              labelText: 'Convert From',
              border: OutlineInputBorder(),
            ),
            items: units[category]!.map((unit) {
              return DropdownMenuItem(value: unit, child: Text(unit));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  fromUnit = value;
                  result = '';
                });
              }
            },
          ),
          const SizedBox(height: 15),
          DropdownButtonFormField<String>(
            initialValue: toUnit,
            decoration: const InputDecoration(
              labelText: 'Convert To',
              border: OutlineInputBorder(),
            ),
            items: units[category]!.map((unit) {
              return DropdownMenuItem(value: unit, child: Text(unit));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  toUnit = value;
                  result = '';
                });
              }
            },
          ),
          const SizedBox(height: 25),
          FilledButton.icon(
            onPressed: calculateConversion,
            icon: const Icon(Icons.calculate),
            label: const Text('Convert'),
          ),
          const SizedBox(height: 20),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                result.isEmpty
                    ? 'Your conversion result will appear here.'
                    : result,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// CGPA CALCULATOR

class Course {
  final String name;
  final int creditUnit;
  final String grade;

  Course({required this.name, required this.creditUnit, required this.grade});

  double get gradePoint {
    switch (grade) {
      case 'A':
        return 5;
      case 'B':
        return 4;
      case 'C':
        return 3;
      case 'D':
        return 2;
      case 'E':
        return 1;
      default:
        return 0;
    }
  }

  double get qualityPoint => gradePoint * creditUnit;
}

class CGPACalculatorScreen extends StatefulWidget {
  const CGPACalculatorScreen({super.key});

  @override
  State<CGPACalculatorScreen> createState() => _CGPACalculatorScreenState();
}

class _CGPACalculatorScreenState extends State<CGPACalculatorScreen> {
  final List<Course> courses = [];

  double get totalCredits =>
      courses.fold(0, (sum, course) => sum + course.creditUnit);

  double get totalQualityPoints =>
      courses.fold(0, (sum, course) => sum + course.qualityPoint);

  double get cgpa {
    if (totalCredits == 0) return 0;
    return totalQualityPoints / totalCredits;
  }

  void addCourse(Course course) {
    setState(() {
      courses.add(course);
    });
  }

  void removeCourse(int index) {
    setState(() {
      courses.removeAt(index);
    });
  }

  void showAddCourseDialog() {
    final nameController = TextEditingController();
    int credit = 3;
    String grade = 'A';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Add Course'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Course Name / Code',
                        hintText: 'CSC 307',
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<int>(
                      initialValue: credit,
                      decoration: const InputDecoration(
                        labelText: 'Credit Unit',
                      ),
                      items: List.generate(6, (index) {
                        final value = index + 1;
                        return DropdownMenuItem(
                          value: value,
                          child: Text('$value Credit Unit'),
                        );
                      }),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            credit = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      initialValue: grade,
                      decoration: const InputDecoration(labelText: 'Grade'),
                      items: ['A', 'B', 'C', 'D', 'E', 'F'].map((item) {
                        return DropdownMenuItem(value: item, child: Text(item));
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            grade = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();

                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a course name.'),
                        ),
                      );
                      return;
                    }

                    addCourse(
                      Course(name: name, creditUnit: credit, grade: grade),
                    );

                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(15),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text('Your CGPA', style: TextStyle(fontSize: 20)),
                const SizedBox(height: 10),
                Text(
                  cgpa.toStringAsFixed(2),
                  style: const TextStyle(
                    fontSize: 45,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                Text('Total Credit Units: ${totalCredits.toInt()}'),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: FilledButton.icon(
            onPressed: showAddCourseDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Course'),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: courses.isEmpty
              ? const Center(
                  child: Text(
                    'No courses added yet.\nTap Add Course to begin.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 6,
                      ),
                      child: ListTile(
                        title: Text(course.name),
                        subtitle: Text(
                          '${course.creditUnit} Credits • '
                          'Grade ${course.grade} • '
                          '${course.gradePoint.toStringAsFixed(0)} Points',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: 'Remove course',
                          onPressed: () => removeCourse(index),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
