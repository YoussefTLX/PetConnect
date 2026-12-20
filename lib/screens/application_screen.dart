
import 'package:flutter/material.dart';

import '../models/application.dart';
import '../services/application_service.dart';

class ApplicationScreen extends StatelessWidget {
  const ApplicationScreen({super.key});


  Future<void> changeStatus(
      BuildContext context,
      AdoptionApplication application,
      String status,
      ) async {
    try {
      await ApplicationService().updateApplicationStatus(
        application.id!,
        status,
      );

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Application $status successfully!'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(


      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background.jpg',
              fit: BoxFit.cover,
            ),
          ),

          Container(
            color: Colors.white.withOpacity(0.82),
          ),

          StreamBuilder<List<AdoptionApplication>>(
            stream: ApplicationService().getShelterApplications(),

            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Text('Error: ${snapshot.error}'),
                );
              }

              final applications = snapshot.data ?? [];

              if (applications.isEmpty) {
                return const Center(
                  child: Text(
                    'No adoption requests yet.',
                    style: TextStyle(fontSize: 18),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: applications.length,

                itemBuilder: (context, index) {
                  final application = applications[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 15),
                    child: Padding(
                      padding: const EdgeInsets.all(15),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            application.petName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text('Applicant: ${application.adopterName}'),

                          const SizedBox(height: 6),

                          Text('Location: ${application.adopterLocation.isEmpty ? 'Not provided' : application.adopterLocation}'),
                          Text('Age: ${application.adopterAge.isEmpty ? 'Not provided' : application.adopterAge}'),
                          Text('Gender: ${application.adopterGender.isEmpty ? 'Not provided' : application.adopterGender}'),

                          const SizedBox(height: 8),

                          Text('Message: ${application.message}'),

                          const SizedBox(height: 8),

                          Text(
                            'Status: ${application.status}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          if (application.status == 'Pending') ...[
                            const SizedBox(height: 15),

                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      changeStatus(
                                        context,
                                        application,
                                        'Approved',
                                      );
                                    },
                                    child: const Text('Approve'),
                                  ),
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      changeStatus(
                                        context,
                                        application,
                                        'Rejected',
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
