import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class AdminDashboard extends StatefulWidget {
  final String token;
  final User user;

  const AdminDashboard({
    super.key,
    required this.token,
    required this.user,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Map<String, dynamic> _content = {};
  bool _isLoading = true;
  String _selectedSection = 'hero';
  bool _isSaving = false;
  String _statusMessage = '';

  // Controllers for hero section
  late TextEditingController _heroTitleController;
  late TextEditingController _heroSubtitleController;

  // Controllers for feature1
  late TextEditingController _feature1TitleController;
  late TextEditingController _feature1DescriptionController;

  // Controllers for feature2
  late TextEditingController _feature2TitleController;
  late TextEditingController _feature2DescriptionController;

  // Controllers for band
  late TextEditingController _bandTitleController;
  late TextEditingController _bandSubtitleController;

  // Controllers for contact
  late TextEditingController _contactEmailController;
  late TextEditingController _contactSupportController;
  late TextEditingController _contactSocialController;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadContent();
  }

  void _initializeControllers() {
    _heroTitleController = TextEditingController();
    _heroSubtitleController = TextEditingController();
    _feature1TitleController = TextEditingController();
    _feature1DescriptionController = TextEditingController();
    _feature2TitleController = TextEditingController();
    _feature2DescriptionController = TextEditingController();
    _bandTitleController = TextEditingController();
    _bandSubtitleController = TextEditingController();
    _contactEmailController = TextEditingController();
    _contactSupportController = TextEditingController();
    _contactSocialController = TextEditingController();
  }

  void _loadContent() async {
    try {
      final content = await ApiService.getContent();
      setState(() {
        _content = content;
        _populateControllers();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Failed to load content';
      });
    }
  }

  void _populateControllers() {
    if (_content['hero'] != null) {
      _heroTitleController.text = _content['hero']['title'] ?? '';
      _heroSubtitleController.text = _content['hero']['subtitle'] ?? '';
    }

    if (_content['feature1'] != null) {
      _feature1TitleController.text = _content['feature1']['title'] ?? '';
      _feature1DescriptionController.text =
          _content['feature1']['description'] ?? '';
    }

    if (_content['feature2'] != null) {
      _feature2TitleController.text = _content['feature2']['title'] ?? '';
      _feature2DescriptionController.text =
          _content['feature2']['description'] ?? '';
    }

    if (_content['band'] != null) {
      _bandTitleController.text = _content['band']['title'] ?? '';
      _bandSubtitleController.text = _content['band']['subtitle'] ?? '';
    }

    if (_content['contact'] != null) {
      _contactEmailController.text = _content['contact']['email'] ?? '';
      _contactSupportController.text = _content['contact']['support'] ?? '';
      _contactSocialController.text = _content['contact']['social'] ?? '';
    }
  }

  void _saveSection() async {
    setState(() {
      _isSaving = true;
      _statusMessage = '';
    });

    try {
      Map<String, dynamic> sectionData = {};

      switch (_selectedSection) {
        case 'hero':
          sectionData = {
            'title': _heroTitleController.text,
            'subtitle': _heroSubtitleController.text,
          };
          break;
        case 'feature1':
          sectionData = {
            'title': _feature1TitleController.text,
            'description': _feature1DescriptionController.text,
          };
          break;
        case 'feature2':
          sectionData = {
            'title': _feature2TitleController.text,
            'description': _feature2DescriptionController.text,
          };
          break;
        case 'band':
          sectionData = {
            'title': _bandTitleController.text,
            'subtitle': _bandSubtitleController.text,
          };
          break;
        case 'contact':
          sectionData = {
            'email': _contactEmailController.text,
            'support': _contactSupportController.text,
            'social': _contactSocialController.text,
          };
          break;
      }

      await ApiService.updateSection(
        token: widget.token,
        section: _selectedSection,
        data: sectionData,
      );

      setState(() {
        _isSaving = false;
        _statusMessage = 'Section saved successfully!';
      });

      _showSuccessSnackBar('Section updated successfully');
    } catch (e) {
      setState(() {
        _isSaving = false;
        _statusMessage = 'Error saving section';
      });
      _showErrorSnackBar('Failed to save section');
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.withValues(alpha: 0.8),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _logout() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 800;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1215),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F24),
        title: Text(
          'Admin Dashboard',
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF8BA898),
          ),
        ),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.person_outline,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.user.email,
                  style: GoogleFonts.inter(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 24),
                ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, size: 16),
                  label: Text(
                    'Logout',
                    style: GoogleFonts.inter(fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.withValues(alpha: 0.3),
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: const AlwaysStoppedAnimation(Color(0xFF8BA898)),
              ),
            )
          : Row(
              children: [
                // Sidebar
                if (!isNarrow)
                  Container(
                    width: 220,
                    color: const Color(0xFF1A1F24),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Page Sections',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.5),
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildSectionButton('hero', 'Hero Section'),
                            _buildSectionButton('feature1', 'Feature 1'),
                            _buildSectionButton('feature2', 'Feature 2'),
                            _buildSectionButton('band', 'Band Section'),
                            _buildSectionButton('contact', 'Contact Info'),
                          ],
                        ),
                      ),
                    ),
                  ),
                // Main content
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.all(isNarrow ? 16 : 32),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 700),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Section title
                            Text(
                              _getSectionTitle(_selectedSection),
                              style: GoogleFonts.outfit(
                                fontSize: 28,
                                fontWeight: FontWeight.w400,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _getSectionDescription(_selectedSection),
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Form fields
                            _buildSectionForm(),
                            const SizedBox(height: 32),

                            // Save button
                            ElevatedButton(
                              onPressed: _isSaving ? null : _saveSection,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8BA898),
                                disabledBackgroundColor:
                                    const Color(0xFF8BA898)
                                        .withValues(alpha: 0.5),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 12,
                                ),
                              ),
                              child: _isSaving
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          height: 16,
                                          width: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation(
                                              Colors.white
                                                  .withValues(alpha: 0.8),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Saving...',
                                          style: GoogleFonts.inter(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      'Save Changes',
                                      style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSectionButton(String section, String label) {
    final isSelected = _selectedSection == section;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedSection = section;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF8BA898).withValues(alpha: 0.15)
              : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: isSelected
                  ? const Color(0xFF8BA898)
                  : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? const Color(0xFF8BA898)
                : Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionForm() {
    switch (_selectedSection) {
      case 'hero':
        return _buildFormField(
          'Hero Title',
          _heroTitleController,
          'e.g., BlueMesh',
        );
      case 'feature1':
        return Column(
          children: [
            _buildFormField(
              'Feature 1 Title',
              _feature1TitleController,
              'e.g., Connected When It Counts',
            ),
            const SizedBox(height: 16),
            _buildFormField(
              'Feature 1 Description',
              _feature1DescriptionController,
              'Description for feature 1',
              maxLines: 4,
            ),
          ],
        );
      case 'feature2':
        return Column(
          children: [
            _buildFormField(
              'Feature 2 Title',
              _feature2TitleController,
              'e.g., Never Lose Your Pack',
            ),
            const SizedBox(height: 16),
            _buildFormField(
              'Feature 2 Description',
              _feature2DescriptionController,
              'Description for feature 2',
              maxLines: 4,
            ),
          ],
        );
      case 'band':
        return Column(
          children: [
            _buildFormField(
              'Band Title',
              _bandTitleController,
              'e.g., The BlueMesh Band',
            ),
            const SizedBox(height: 16),
            _buildFormField(
              'Band Subtitle',
              _bandSubtitleController,
              'e.g., Engineered for adventure',
            ),
          ],
        );
      case 'contact':
        return Column(
          children: [
            _buildFormField(
              'Email Address',
              _contactEmailController,
              'e.g., hello@bluemesh.io',
            ),
            const SizedBox(height: 16),
            _buildFormField(
              'Support Email',
              _contactSupportController,
              'e.g., support@bluemesh.io',
            ),
            const SizedBox(height: 16),
            _buildFormField(
              'Social Media Handle',
              _contactSocialController,
              'e.g., @bluemesh',
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildFormField(
    String label,
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          minLines: maxLines > 1 ? maxLines : 1,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.inter(
              color: Colors.white.withValues(alpha: 0.2),
            ),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: BorderSide(
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(
                color: Color(0xFF8BA898),
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
          style: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  String _getSectionTitle(String section) {
    switch (section) {
      case 'hero':
        return 'Hero Section';
      case 'feature1':
        return 'Feature 1';
      case 'feature2':
        return 'Feature 2';
      case 'band':
        return 'Band Section';
      case 'contact':
        return 'Contact Information';
      default:
        return 'Section';
    }
  }

  String _getSectionDescription(String section) {
    switch (section) {
      case 'hero':
        return 'Edit the main hero section with title and subtitle';
      case 'feature1':
        return 'Update the first feature section content';
      case 'feature2':
        return 'Update the second feature section content';
      case 'band':
        return 'Edit the band/product section details';
      case 'contact':
        return 'Manage contact information and social media';
      default:
        return 'Edit section content';
    }
  }

  @override
  void dispose() {
    _heroTitleController.dispose();
    _heroSubtitleController.dispose();
    _feature1TitleController.dispose();
    _feature1DescriptionController.dispose();
    _feature2TitleController.dispose();
    _feature2DescriptionController.dispose();
    _bandTitleController.dispose();
    _bandSubtitleController.dispose();
    _contactEmailController.dispose();
    _contactSupportController.dispose();
    _contactSocialController.dispose();
    super.dispose();
  }
}
