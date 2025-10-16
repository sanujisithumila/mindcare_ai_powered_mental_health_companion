import 'package:flutter/material.dart';
import 'package:mindcare_ai_powered_mental_health_companion/Components/question_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Store responses
  final Map<String, dynamic> responses = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F8FF),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 🔹 Modern top section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF6D9EEB), Color(0xFF3C78D8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Welcome Back 👋',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'How are you feeling today?',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🔹 Personal Questions
              QuestionCard(
                question: "How would you rate your overall mood today?",
                minValue: 1,
                maxValue: 5,
                onChanged: (val) =>
                    setState(() => responses['mood'] = val.toDouble()),
              ),
              QuestionCard(
                question: "How stressed are you feeling right now?",
                minValue: 1,
                maxValue: 5,
                onChanged: (val) =>
                    setState(() => responses['stress'] = val.toDouble()),
              ),
              QuestionCard(
                question: "How much energy do you have today?",
                minValue: 1,
                maxValue: 5,
                onChanged: (val) =>
                    setState(() => responses['energy'] = val.toDouble()),
              ),
              QuestionCard(
                question: "How many hours did you sleep last night?",
                isNumeric: true,
                onChanged: (val) =>
                    setState(() => responses['sleep'] = val.toInt()),
              ),

              const SizedBox(height: 10),

              // 🔹 Scientific (PSS-based) Questions
              QuestionCard(
                question: "How often did you feel nervous or stressed?",
                minValue: 1,
                maxValue: 5,
                onChanged: (val) =>
                    setState(() => responses['q1'] = val.toDouble()),
              ),
              QuestionCard(
                question:
                    "How often did you feel that things were out of control?",
                minValue: 1,
                maxValue: 5,
                onChanged: (val) =>
                    setState(() => responses['q2'] = val.toDouble()),
              ),
              QuestionCard(
                question:
                    "How often did you feel difficulties were piling up so high that you could not overcome them?",
                minValue: 1,
                maxValue: 5,
                onChanged: (val) =>
                    setState(() => responses['q3'] = val.toDouble()),
              ),
              QuestionCard(
                question:
                    "How often did you feel upset because of something unexpected?",
                minValue: 1,
                maxValue: 5,
                onChanged: (val) =>
                    setState(() => responses['q4'] = val.toDouble()),
              ),

              const SizedBox(height: 20),

              // 🔹 Submit button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3C78D8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 14,
                  ),
                ),
                onPressed: () {
                  debugPrint(responses.toString());
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Responses submitted successfully!"),
                    ),
                  );
                },
                child: const Text(
                  "Submit",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
