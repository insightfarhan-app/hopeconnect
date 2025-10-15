import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Privacy Policy"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.red.shade700, Colors.redAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        elevation: 5,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionCard(
                theme,
                "Introduction",
                "We value your privacy. This Privacy Policy explains how we collect, use, and protect your information when you use our app. By using our services, you agree to the practices outlined in this policy.",
              ),
              _sectionCard(
                theme,
                "Information We Collect",
                "1. Personal details such as your name, email, and contact number.\n"
                    "2. Location data for matching nearby donors and requests.\n"
                    "3. Usage data like pages visited, actions taken, and device details.",
              ),
              _sectionCard(
                theme,
                "How We Use Your Information",
                "We use your data to:\n"
                    "- Connect donors and requesters efficiently.\n"
                    "- Improve app performance and security.\n"
                    "- Notify you of requests, updates, and opportunities to help.",
              ),
              _sectionCard(
                theme,
                "Data Sharing",
                "We do not sell or rent your data. Your information is shared only when:\n"
                    "- It’s required to connect donors and requesters.\n"
                    "- We comply with legal obligations.\n"
                    "- You provide explicit consent.",
              ),
              _sectionCard(
                theme,
                "Data Security",
                "We use industry-standard measures to safeguard your personal information. "
                    "However, no system is 100% secure, and we cannot guarantee complete protection.",
              ),
              _sectionCard(
                theme,
                "Your Rights",
                "You have the right to:\n"
                    "- Access the information we store about you.\n"
                    "- Request corrections to inaccurate data.\n"
                    "- Request deletion of your account and related data.",
              ),
              _sectionCard(
                theme,
                "Updates to this Policy",
                "We may update this Privacy Policy to reflect changes in our practices. "
                    "We encourage you to review it periodically for the latest information.",
              ),
              _sectionCard(
                theme,
                "Contact Us",
                "If you have questions or concerns, please contact us at:\n"
                    "📧 farhanappdev@gmail.com",
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  "© 2025 HOPEconnect. All rights reserved.",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 Reusable section card for a neat UI
  Widget _sectionCard(ThemeData theme, String title, String content) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.red.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade800,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
