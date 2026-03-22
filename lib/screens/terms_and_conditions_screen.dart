import 'package:flutter/material.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0E365E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Terms & Conditions",
          style: TextStyle(
            color: Color(0xFF0E365E),
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0E365E), Color(0xFF00BFA5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: const [
                  Icon(Icons.info_outline, color: Colors.white, size: 28),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Please read these terms carefully before using MindCare",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSection(
              "1. Acceptance of Terms",
              "By downloading, installing, or using the MindCare application ('App'), you agree to be bound by these Terms and Conditions ('Terms'). If you do not agree to these Terms, please do not use our App.\n\nThese Terms constitute a legally binding agreement between you and MindCare regarding your use of our mental health services and platform.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "2. Description of Service",
              "MindCare provides digital mental health services including but not limited to:\n\n• AI-powered mental health assessments\n• Mood tracking and analysis\n• Therapeutic exercises and interventions\n• Emergency resources and crisis support\n• Connection to licensed mental health professionals\n\nOur services are designed to complement, not replace, professional mental health care.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "3. User Eligibility",
              "You must be at least 13 years old to use this App. Users under 18 must have parental or guardian consent. By using the App, you represent that you meet these age requirements.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "4. User Account and Security",
              "You are responsible for:\n\n• Maintaining the confidentiality of your account credentials\n• All activities that occur under your account\n• Notifying us immediately of any unauthorized access\n• Ensuring the accuracy of your account information",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "5. Privacy and Data Protection",
              "Your privacy is important to us. Please review our Privacy Policy to understand how we collect, use, and protect your personal and health information. All health information is treated as Protected Health Information under applicable laws.",
            ),
            const SizedBox(height: 24),
            _buildWarningSection(
              "6. Limitations of Service",
              "MindCare is NOT a substitute for professional medical advice, diagnosis, or treatment. If you are experiencing a mental health crisis, please:\n\n• Call emergency services (911)\n• Contact a crisis hotline\n• Visit your nearest emergency room\n\nOur AI-powered tools are designed to provide support and guidance but cannot replace licensed mental health professionals.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "7. User Conduct",
              "You agree NOT to:\n\n• Use the App for any illegal purposes\n• Harass, abuse, or harm others\n• Share false or misleading information\n• Attempt to breach our security measures\n• Reverse engineer or modify the App\n• Use the App in any way that could damage our services",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "8. Intellectual Property",
              "All content, features, and functionality of the App, including but not limited to text, graphics, logos, and software, are owned by MindCare and protected by copyright, trademark, and other intellectual property laws.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "9. Termination",
              "We reserve the right to suspend or terminate your account if you violate these Terms. You may also terminate your account at any time by contacting us or using the in-app settings.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "10. Disclaimer of Warranties",
              "The App is provided 'as is' without warranties of any kind. We do not guarantee that the App will be error-free, secure, or continuously available.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "11. Limitation of Liability",
              "To the maximum extent permitted by law, MindCare shall not be liable for any indirect, incidental, special, consequential, or punitive damages arising from your use of the App.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "12. Changes to Terms",
              "We may modify these Terms at any time. We will notify you of significant changes through the App or via email. Continued use of the App after changes constitutes acceptance of the modified Terms.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "13. Contact Information",
              "For questions about these Terms, please contact us at:\n\nEmail: support@mindcare.com\nWebsite: www.mindcare.com",
            ),
            const SizedBox(height: 32),
            Center(
              child: Text(
                "Last Updated: February 2026",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0E365E),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningSection(String title, String content) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.red.shade700,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Colors.red.shade900,
            ),
          ),
        ],
      ),
    );
  }
}
