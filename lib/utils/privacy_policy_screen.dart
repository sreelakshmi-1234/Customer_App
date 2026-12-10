import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Privacy Policy")),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: PrivacyContent(),
        ),
      ),
    );
  }
}

class PrivacyContent extends StatelessWidget {
  const PrivacyContent({super.key});

  TextStyle get headingStyle =>
      const TextStyle(fontSize: 18, fontWeight: FontWeight.bold);

  TextStyle get subHeadingStyle =>
      const TextStyle(fontSize: 16, fontWeight: FontWeight.w600);

  TextStyle get normalStyle => const TextStyle(fontSize: 14, height: 1.6);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 01 Information We Collect
        Text("01. Information We Collect", style: headingStyle),
        const SizedBox(height: 8),

        Text("Personal Information", style: subHeadingStyle),
        Text(
          "We may collect personal information including your name, email address, phone number, postal address, date of birth, and medical/dental history relevant to your treatment.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),

        Text("Health Information", style: subHeadingStyle),
        Text(
          "We collect health-related information such as dental records, X-rays, treatment plans, medical history, allergies, and current medications necessary for providing safe and effective care.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),

        Text("Usage Data", style: subHeadingStyle),
        Text(
          "We automatically collect information such as IP address, browser type, device information, pages visited, time spent, and referring URLs.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 02 How We Use Information
        Text("02. How We Use Your Information", style: headingStyle),
        const SizedBox(height: 8),

        Text(
          "We use your information to provide, maintain, and improve our dental care coordination services including appointment scheduling, treatment coordination, and managing patient records.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),

        Text(
          "We may send appointment reminders, treatment updates, and respond to inquiries. Promotional communication will only be sent with your consent.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 03 Information Sharing
        Text("03. Information Sharing", style: headingStyle),
        const SizedBox(height: 8),

        Text(
          "We share health information with partner dental clinics in India and the USA to coordinate your care in compliance with healthcare regulations.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),

        Text(
          "We may share information with trusted service providers who assist in operating our services. They are contractually obligated to maintain confidentiality.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),

        Text(
          "We may disclose information when required by law or to protect rights and safety.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 04 Data Security
        Text("04. Data Security", style: headingStyle),
        const SizedBox(height: 8),

        Text(
          "We implement industry-standard security measures including encryption, secure servers, firewalls, and access controls.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),

        Text(
          "We retain information only as long as necessary or as required by law.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 05 Your Rights
        Text("05. Your Rights", style: headingStyle),
        const SizedBox(height: 8),

        Text(
          "You may request access, correction, or deletion of your personal information subject to legal requirements.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),

        Text(
          "You may opt out of promotional communications but not essential service communications.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 06 International Transfers
        Text("06. International Data Transfers", style: headingStyle),
        const SizedBox(height: 8),

        Text(
          "Your information may be transferred between India and the USA. We ensure appropriate safeguards are in place in compliance with applicable data protection laws.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 07 Policy Updates
        Text("07. Policy Updates", style: headingStyle),
        const SizedBox(height: 8),

        Text(
          "We may update this Privacy Policy from time to time. Continued use of our services constitutes acceptance of the updated policy.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 08 Contact
        Text("08. Contact Us", style: headingStyle),
        const SizedBox(height: 8),

        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text("Email: ", style: normalStyle),
                InkWell(
                  onTap: () async {
                    try {
                      final uri = Uri.parse('mailto:privacy@atidinricare.com');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.platformDefault);
                      }
                    } catch (_) {}
                  },
                  child: Text(
                    "privacy@atidinricare.com",
                    style: normalStyle.copyWith(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text("Phone: ", style: normalStyle),
                InkWell(
                  onTap: () async {
                    try {
                      final uri = Uri.parse('tel:+919030991859');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.platformDefault);
                      }
                    } catch (_) {}
                  },
                  child: Text(
                    "+91 90309 91859",
                    style: normalStyle.copyWith(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 30),
      ],
    );
  }
}
