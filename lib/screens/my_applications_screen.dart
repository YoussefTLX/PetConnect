import 'package:flutter/material.dart';
import '../models/application.dart';
import '../services/application_service.dart';
// PetConnect color palette used by this page.
const Color _navy = Color(0xFF202B49);
const Color _coral = Color(0xFFE24832);
const Color _cream = Color(0xFFFFF8F0);

// Displays the signed-in adopter's Firebase applications.
class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});


  // Assign a clear color to each application status.
  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return const Color(0xFF27845B);
      case 'rejected':
        return const Color(0xFFC9493D);
      default:
        return const Color(0xFFB7791F);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,

      // Same logo and navigation bar style as the Home screen.


      // Background image and light layer keep application text readable.
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(
              color: Colors.white.withOpacity(0.25),
            ),
          ),

          // Listen to the existing Firebase applications stream.
          StreamBuilder<List<AdoptionApplication>>(
            stream: ApplicationService().getAdopterApplications(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('Could not load applications: ${snapshot.error}'),
                  ),
                );
              }

              final applications = snapshot.data ?? [];

              // Empty state shown before the adopter submits an application.
              if (applications.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 56,
                          color: _navy,
                        ),
                        SizedBox(height: 14),
                        Text(
                          'No applications yet',
                          style: TextStyle(
                            color: _navy,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'When you apply to adopt a pet, it will appear here.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Show each application in a separate card.
              return ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  const Text(
                    'Your applications',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Follow the progress of your adoption requests.',
                  ),
                  const SizedBox(height: 18),

                  ...applications.map((application) {
                    final statusColor = getStatusColor(application.status);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      color: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(17),
                        side: BorderSide(
                          color: statusColor.withOpacity(0.22),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(17),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Pet name and application status.
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 48,
                                  width: 48,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8E6DF),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(
                                    Icons.pets,
                                    color: _coral,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      application.petName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: _navy,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    application.status,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // The message originally sent to the shelter.
                            const Text(
                              'Your message',
                              style: TextStyle(
                                color: _navy,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              application.message,
                              style: const TextStyle(
                                color: Color(0xFF555B68),
                                height: 1.4,
                              ),
                            ),

                            // Display submission date when available.
                            if (application.createdAt != null) ...[
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 15,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'Submitted ${application.createdAt!.toString().substring(0, 10)}',
                                    style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
