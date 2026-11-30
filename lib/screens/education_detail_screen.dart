import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({super.key, required this.education});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final courses = education.courseworkList.isNotEmpty
        ? education.courseworkList
        : education.coursework
              .split('\n')
              .map((line) => line.trim())
              .where((line) => line.isNotEmpty)
              .toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C0E),
      appBar: AppBar(
        title: Text(
          education.degree,
          style: const TextStyle(
            color: Color(0xFFFF6A00),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF12151A),
        iconTheme: const IconThemeData(color: Color(0xFFFF6A00)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Container(color: const Color(0xFFFF6A00), height: 2.0),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          color: const Color(0xFF14171D),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: Color(0x99FF6A00), width: 1.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  education.degree,
                  style: const TextStyle(
                    color: Color(0xFFF3F4F6),
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'INSTITUTION',
                  style: TextStyle(
                    color: Color(0xFFFF6A00),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  education.institution,
                  style: const TextStyle(
                    color: Color(0xFFE5E7EB),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'TIME PERIOD',
                  style: TextStyle(
                    color: Color(0xFFFF6A00),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  education.dateRange,
                  style: const TextStyle(
                    color: Color(0xFFE5E7EB),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'LOCATION',
                  style: TextStyle(
                    color: Color(0xFFFF6A00),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  education.location.trim().isEmpty
                      ? 'Not specified'
                      : education.location,
                  style: const TextStyle(
                    color: Color(0xFFE5E7EB),
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 16),

                Text(
                  education.descriptionHeader.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFFFF6A00),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                if (courses.isEmpty)
                  const Text(
                    'No coursework listed.',
                    style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
                  )
                else
                  ...courses.map(
                    (course) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '• $course',
                        style: const TextStyle(
                          color: Color(0xFFE5E7EB),
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                const Text(
                  'STARS',
                  style: TextStyle(
                    color: Color(0xFFFF6A00),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  education.starredByNames.trim().isEmpty
                      ? '${education.starCount} star(s)'
                      : '${education.starCount} star(s) • Starred by: ${education.starredByNames}',
                  style: const TextStyle(
                    color: Color(0xFFE5E7EB),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
