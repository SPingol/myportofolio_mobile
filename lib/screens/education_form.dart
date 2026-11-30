import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _degree = '';
  String _institution = '';
  String _dateRange = '';
  String _descriptionHeader = 'Coursework:';
  String _coursework = '';
  String _location = '';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final allowed = await ensureLoggedIn(context);
      if (!mounted || allowed) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    });
  }

  InputDecoration _buildInputDecoration(String label, String hint) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFF14171D),
      labelStyle: const TextStyle(color: Color(0xFFE5E7EB)),
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5.0),
        borderSide: const BorderSide(color: Color(0x99FF6A00)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5.0),
        borderSide: const BorderSide(color: Color(0xFFFF6A00), width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5.0),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5.0),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2.0),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final allowed = await ensureLoggedIn(context);
    if (!mounted || !allowed) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _isSubmitting = true;
    });

    final newEducation = Education(
      degree: _degree.trim(),
      institution: _institution.trim(),
      dateRange: _dateRange.trim(),
      descriptionHeader: _descriptionHeader.trim(),
      coursework: _coursework.trim(),
      location: _location.trim(),
    );

    try {
      final created = await context.read<ApiClient>().createEducation(
        newEducation,
        token: token,
      );
      if (!mounted) return;


      setState(() {
        _isSubmitting = false;
      });

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            backgroundColor: const Color(0xFF14171D),
            title: const Text(
              'Education added successfully!',
              style: TextStyle(color: Color(0xFFFF6A00)),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Degree: ${created.degree}'),
                  Text('Institution: ${created.institution}'),
                  Text('Time Period: ${created.dateRange}'),
                  Text(
                    'Location: ${created.location.trim().isEmpty ? "-" : created.location}',
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'OK',
                  style: TextStyle(color: Color(0xFFFF6A00)),
                ),
              ),
            ],
          );
        },
      );

      if (!mounted) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context, true);
      } else {
        await Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const EducationListScreen()),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF9B1C1C),
              content: Text(
                'Session expired (401). Please log in again.',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
        await ensureLoggedIn(context);
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF9B1C1C),
              content: Text(
                'Failed to create education (status ${e.statusCode}): ${e.message}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
      }
    } on Exception catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9B1C1C),
            content: Text(
              'Network error: $e',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0C0E),
      appBar: AppBar(
        title: const Text(
          'ADD EDUCATION',
          style: TextStyle(
            color: Color(0xFFFF6A00),
            fontWeight: FontWeight.bold,
            letterSpacing: 1.8,
          ),
        ),
        backgroundColor: const Color(0xFF12151A),
        iconTheme: const IconThemeData(color: Color(0xFFFF6A00)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2.0),
          child: Container(color: const Color(0xFFFF6A00), height: 2.0),
        ),
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: TextFormField(
                  style: const TextStyle(color: Color(0xFFF3F4F6)),
                  decoration: _buildInputDecoration(
                    'Degree / Level',
                    'Example: S1 Ilmu Komputer KKI',
                  ),
                  maxLength: 255,
                  onChanged: (value) => setState(() => _degree = value),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a degree or education level.';
                    }
                    if (value.trim().length > 255) {
                      return 'Degree cannot exceed 255 characters.';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: TextFormField(
                  style: const TextStyle(color: Color(0xFFF3F4F6)),
                  decoration: _buildInputDecoration(
                    'Institution',
                    'Example: Universitas Indonesia',
                  ),
                  maxLength: 255,
                  onChanged: (value) => setState(() => _institution = value),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter an institution name.';
                    }
                    if (value.trim().length > 255) {
                      return 'Institution cannot exceed 255 characters.';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: TextFormField(
                  style: const TextStyle(color: Color(0xFFF3F4F6)),
                  decoration: _buildInputDecoration(
                    'Time Period',
                    'Example: 2025 – Present',
                  ),
                  maxLength: 100,
                  onChanged: (value) => setState(() => _dateRange = value),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a time period.';
                    }
                    if (value.trim().length > 100) {
                      return 'Time period cannot exceed 100 characters.';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: TextFormField(
                  initialValue: _descriptionHeader,
                  style: const TextStyle(color: Color(0xFFF3F4F6)),
                  decoration: _buildInputDecoration(
                    'Description Header',
                    'Example: Coursework:',
                  ),
                  maxLength: 255,
                  onChanged: (value) =>
                      setState(() => _descriptionHeader = value),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a description header.';
                    }
                    if (value.trim().length > 255) {
                      return 'Description header cannot exceed 255 characters.';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: TextFormField(
                  maxLines: 4,
                  style: const TextStyle(color: Color(0xFFF3F4F6)),
                  decoration: _buildInputDecoration(
                    'Coursework (Newline Separated)',
                    'Data Structures\nAlgorithms\nDatabases',
                  ),
                  onChanged: (value) => setState(() => _coursework = value),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter at least one coursework item.';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: TextFormField(
                  style: const TextStyle(color: Color(0xFFF3F4F6)),
                  decoration: _buildInputDecoration(
                    'Location (Optional)',
                    'Example: Depok, Indonesia',
                  ),
                  maxLength: 255,
                  onChanged: (value) => setState(() => _location = value),
                  validator: (value) {
                    if (value != null &&
                        value.isNotEmpty &&
                        value.trim().isEmpty) {
                      return 'Location cannot contain only spaces.';
                    }
                    if (value != null && value.trim().length > 255) {
                      return 'Location cannot exceed 255 characters.';
                    }
                    return null;
                  },
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6A00),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Save',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
