import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          "Privacy Policy",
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
                  Icon(Icons.shield_outlined, color: Colors.white, size: 28),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Your privacy and data security are our top priorities",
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
              "1. Information We Collect",
              "At MindCare, we collect information to provide you with personalized mental health services. The types of information we collect include:",
            ),
            const SizedBox(height: 16),
            _buildSubSection(
              "Personal Information",
              "• Name, email address, and phone number\n• Date of birth and demographic information\n• Profile picture (optional)\n• Emergency contact information",
            ),
            const SizedBox(height: 16),
            _buildSubSection(
              "Health Information",
              "• Mood tracking data and mental health assessments\n• Chat conversations with our AI chatbot\n• Therapy session notes and progress reports\n• Medication tracking and adherence data",
            ),
            const SizedBox(height: 16),
            _buildImportantNote(
              "All health information is considered Protected Health Information under applicable privacy laws.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "2. How We Use Your Information",
              "We use your information to:\n\n• Provide personalized mental health support\n• Analyze mood patterns and mental health trends\n• Connect you with appropriate mental health professionals\n• Send appointment reminders and notifications\n• Improve our AI algorithms and services\n• Ensure platform security and prevent fraud\n• Comply with legal obligations",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "3. Information Sharing",
              "We do NOT sell your personal information. We may share your information only in the following circumstances:\n\n• With your consent\n• With licensed therapists you choose to consult\n• With emergency services if we believe you're in immediate danger\n• To comply with legal requirements or court orders\n• With service providers who assist in our operations (under strict confidentiality agreements)",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "4. Data Security",
              "We implement industry-standard security measures:\n\n• End-to-end encryption for chat conversations\n• Secure data storage with encryption at rest\n• Regular security audits and penetration testing\n• Two-factor authentication options\n• Strict access controls for our staff\n• HIPAA-compliant infrastructure",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "5. Data Retention",
              "We retain your information for as long as:\n\n• Your account is active\n• Required to provide you services\n• Necessary for legal or regulatory compliance\n• Required for dispute resolution\n\nYou can request deletion of your data at any time, subject to legal requirements.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "6. Your Rights",
              "You have the right to:\n\n• Access your personal information\n• Correct inaccurate data\n• Request deletion of your data\n• Export your data\n• Opt-out of non-essential communications\n• Withdraw consent for data processing\n• File a complaint with data protection authorities",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "7. Cookies and Tracking",
              "We use cookies and similar technologies to:\n\n• Remember your preferences\n• Analyze app usage and performance\n• Provide personalized content\n• Ensure security\n\nYou can manage cookie preferences in your device settings.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "8. Third-Party Services",
              "Our app may contain links to third-party services. We are not responsible for the privacy practices of these external services. Please review their privacy policies before using them.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "9. Children's Privacy",
              "Our service is not intended for children under 13. If you're between 13-18, you must have parental consent. We do not knowingly collect information from children under 13.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "10. International Users",
              "Your information may be transferred and processed in countries other than your own. We ensure appropriate safeguards are in place for international data transfers.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "11. Changes to Privacy Policy",
              "We may update this Privacy Policy from time to time. We will notify you of significant changes through:\n\n• In-app notifications\n• Email notifications\n• Notice on our website\n\nContinued use after changes constitutes acceptance.",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "12. Contact Us",
              "For privacy-related questions or concerns:\n\nEmail: privacy@mindcare.com\nPrivacy Officer: privacy.officer@mindcare.com\nMailing Address: [Your Company Address]\nWebsite: www.mindcare.com/privacy",
            ),
            const SizedBox(height: 24),
            _buildSection(
              "13. Your Consent",
              "By using MindCare, you consent to the collection and use of your information as described in this Privacy Policy.",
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

  Widget _buildSubSection(String title, String content) {
    return Container(
      margin: const EdgeInsets.only(left: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF0E365E),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImportantNote(String content) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade300, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.amber.shade800, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: Colors.amber.shade900,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
