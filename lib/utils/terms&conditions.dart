import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Terms of Service")),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: TermsContent(),
        ),
      ),
    );
  }
}

class TermsContent extends StatelessWidget {
  const TermsContent({super.key});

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
        // 01 Acceptance
        Text("01. Acceptance of Terms", style: headingStyle),
        const SizedBox(height: 8),
        Text("Agreement", style: subHeadingStyle),
        Text(
          "By accessing or using Athidi NRI Care services, website, or mobile applications, you agree to be bound by these Terms of Service. If you do not agree to all terms and conditions, you may not access or use our services.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),
        Text("Eligibility", style: subHeadingStyle),
        Text(
          "You must be at least 18 years of age to use our services. For patients under 18, a parent or legal guardian must agree to these terms on their behalf.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),
        Text("Modifications", style: subHeadingStyle),
        Text(
          "We reserve the right to modify these terms at any time. Changes will be effective immediately upon posting. Continued use constitutes acceptance of revised terms.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 02 Services
        Text("02. Our Services", style: headingStyle),
        const SizedBox(height: 8),
        Text(
          "Athidi NRI Care provides dental care coordination services for NRIs, connecting patients with partner dental clinics in India and facilitating follow-up care in the United States.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),
        Text(
          "We act as a coordination service and are not a healthcare provider. All treatments are provided by licensed independent dental professionals.",
          style: normalStyle,
        ),
        const SizedBox(height: 8),
        Text(
          "Information provided is for general informational purposes only and does not constitute medical advice.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 03 User Obligations
        Text("03. User Obligations", style: headingStyle),
        const SizedBox(height: 8),
        Text(
          "You agree to provide accurate, current, and complete information. You are responsible for maintaining account confidentiality and complying with applicable laws.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 04 Payments
        Text("04. Payments & Pricing", style: headingStyle),
        const SizedBox(height: 8),
        Text(
          "Treatment costs are determined by partner clinics. Coordination fees may apply and will be disclosed prior to booking. You are responsible for applicable taxes.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 05 Cancellation
        Text("05. Cancellation & Refunds", style: headingStyle),
        const SizedBox(height: 8),
        Text(
          "Cancellation policies vary by service. Refunds for treatments are subject to the treating clinic’s policies. Coordination fees may be non-refundable once services are rendered.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 06 Liability
        Text("06. Limitation of Liability", style: headingStyle),
        const SizedBox(height: 8),
        Text(
          "Services are provided 'as is' without warranties. We are not responsible for treatment outcomes. Total liability shall not exceed the amount paid in the preceding 12 months.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 07 Termination
        Text("07. Termination", style: headingStyle),
        const SizedBox(height: 8),
        Text(
          "You may stop using services at any time. We may suspend or terminate access for violations. Certain provisions survive termination.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 08 Dispute
        Text("08. Dispute Resolution", style: headingStyle),
        const SizedBox(height: 8),
        Text(
          "These terms are governed by Indian law. Disputes shall first be attempted informally. Unresolved disputes shall be settled through arbitration in Hyderabad, India.",
          style: normalStyle,
        ),

        const SizedBox(height: 20),

        // 09 Contact
        Text("09. Contact Information", style: headingStyle),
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
                      final uri = Uri.parse('mailto:legal@atidinricare.com');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri, mode: LaunchMode.platformDefault);
                      }
                    } catch (_) {}
                  },
                  child: Text(
                    "legal@atidinricare.com",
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
