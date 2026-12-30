import 'package:flutter/material.dart';

void main() {
  runApp(const StudentIDApp());
}

class StudentIDApp extends StatefulWidget {
  const StudentIDApp({super.key});

  @override
  State<StudentIDApp> createState() => _StudentIDAppState();
}

class _StudentIDAppState extends State<StudentIDApp> {
  bool isDarkMode = false;

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Student Digital ID',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),

      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),

      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      home: StudentProfileScreen(
        isDarkMode: isDarkMode,
        onThemeToggle: toggleTheme,
      ),
    );
  }
}

class StudentProfileScreen extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;

  const StudentProfileScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Digital ID'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: onThemeToggle,
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Switch theme',
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 15),

            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.indigo,
                      child: Text(
                        'AY',
                        style: TextStyle(
                          fontSize: 35,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      'ARABA YOYINSOLA ISSAC',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Student Digital Identity Card',
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 20),

                    const Divider(),

                    const ProfileInfo(
                      icon: Icons.badge,
                      label: 'Matric Number',
                      value: '24/10MSC050',
                    ),

                    const ProfileInfo(
                      icon: Icons.school,
                      label: 'Department',
                      value: 'Computer Science',
                    ),

                    const ProfileInfo(
                      icon: Icons.layers,
                      label: 'Level',
                      value: '300 Level',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text('About Me', style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 10),

            Card(
              child: const Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'I am a Computer Science student passionate '
                  'about learning programming, building useful '
                  'applications, and solving real-world problems '
                  'through technology.',
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Contact Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),

            const SizedBox(height: 10),

            Card(
              child: const Column(
                children: [
                  ProfileInfo(
                    icon: Icons.email,
                    label: 'Email',
                    value: 'arababolaji067@gmail.com',
                  ),

                  Divider(height: 1),

                  ProfileInfo(
                    icon: Icons.phone,
                    label: 'Phone',
                    value: '08079463101',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'Student Digital ID • Flutter Project 1',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileInfo extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const ProfileInfo({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),

      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelMedium),

                const SizedBox(height: 4),

                Text(value, style: Theme.of(context).textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
