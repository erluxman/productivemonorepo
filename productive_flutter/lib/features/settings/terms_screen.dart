import 'package:flutter/material.dart';
import 'package:productive_flutter/core/navigation/navigation_extension.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSection(
                      context,
                      '1. Acceptance of Terms',
                      'By accessing or using this application, you agree to be '
                          'bound by these Terms & Conditions. If you do not '
                          'agree with any part of these terms, you may not use '
                          'the application.',
                    ),
                    _buildSection(
                      context,
                      '2. Use of the Application',
                      'You agree to use the application only for lawful purposes '
                          'and in a way that does not infringe the rights of, '
                          'restrict, or inhibit anyone else\'s use of the '
                          'application.',
                    ),
                    _buildSection(
                      context,
                      '3. Account',
                      'You are responsible for maintaining the confidentiality '
                          'of your account credentials and for all activities '
                          'that occur under your account.',
                    ),
                    _buildSection(
                      context,
                      '4. Intellectual Property',
                      'All content, features, and functionality of the '
                          'application are owned by us and are protected by '
                          'applicable intellectual property laws.',
                    ),
                    _buildSection(
                      context,
                      '5. Termination',
                      'We may suspend or terminate your access to the '
                          'application at any time, without notice, for conduct '
                          'that we believe violates these terms or is harmful to '
                          'other users.',
                    ),
                    _buildSection(
                      context,
                      '6. Limitation of Liability',
                      'The application is provided "as is" without warranties of '
                          'any kind. We shall not be liable for any indirect, '
                          'incidental, or consequential damages arising from '
                          'your use of the application.',
                    ),
                    _buildSection(
                      context,
                      '7. Governing Law',
                      'These terms are governed by and construed in accordance '
                          'with the laws of the jurisdiction in which we '
                          'operate, without regard to conflict of law '
                          'principles.',
                    ),
                    _buildSection(
                      context,
                      '8. Changes to Terms',
                      'We reserve the right to modify these terms at any time. '
                          'Continued use of the application after changes '
                          'constitutes acceptance of the updated terms.',
                    ),
                    _buildSection(
                      context,
                      '9. Contact',
                      'If you have any questions about these Terms & Conditions, '
                          'please contact us through the support options '
                          'available in the application.',
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pop();
          },
        ),
        Text(
          'Terms & Conditions',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildSection(BuildContext context, String title, String body) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(204),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
