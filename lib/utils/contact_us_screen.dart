import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  Future<void> _launchPhone() async {
    final Uri uri = Uri.parse("tel:+919030991859");
    await launchUrl(uri);
  }

  Future<void> _launchEmail() async {
    final Uri uri = Uri.parse("mailto:contact@atidinricare.com");
    await launchUrl(uri);
  }

  Future<void> _launchWhatsApp() async {
    final Uri uri = Uri.parse("https://wa.me/919030991859"); // WhatsApp link
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Contact Us")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Get in Touch",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "Have questions about your dental journey? We're here to help.",
                style: TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 24),

              // Office Address
              _sectionTitle("Office Address"),
              const SizedBox(height: 8),
              const Text(
                "ATIDI NRIES CARE PRIVATE LIMITED\n\n"
                "H.NO.8-3-229/D/75, Road No. 36,\n"
                "Aditya Enclave, Venkatagiri,\n"
                "Jubilee Hills, Hyderabad,\n"
                "Telangana 500033",
                style: TextStyle(height: 1.6),
              ),

              const SizedBox(height: 24),

              // Phone
              _sectionTitle("Phone"),
              const SizedBox(height: 8),
              InkWell(
                onTap: _launchPhone,
                child: const Text(
                  "+91 90309 91859",
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text("Available 24/7 for your queries"),

              const SizedBox(height: 24),

              // Email
              _sectionTitle("Email"),
              const SizedBox(height: 8),
              InkWell(
                onTap: _launchEmail,
                child: const Text(
                  "contact@atidinricare.com",
                  style: TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text("We'll respond within 24 hours"),

              const SizedBox(height: 24),

              // WhatsApp
              _sectionTitle("WhatsApp"),
              const SizedBox(height: 8),
              InkWell(
                onTap: _launchWhatsApp,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    "Chat with us",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text("Quick responses on WhatsApp"),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }
}
