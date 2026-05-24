import 'dart:io';
import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:midcworker/helpers/app_colors.dart';
import 'package:midcworker/screens/home/home_screen.dart';
import 'package:midcworker/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen>
    with SingleTickerProviderStateMixin {
  final _step1Key = GlobalKey<FormState>();
  final _step4Key = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _bioController = TextEditingController();
  final _ageController = TextEditingController();
  final _dobController = TextEditingController();
  DateTime? _selectedDob;

  final List<String> _selectedSkills = [];
  bool _showCustomSkillField = false;
  final _customSkillController = TextEditingController();
  String? _selectedExperience;
  final _currentCompanyController = TextEditingController();

  final _institutionController = TextEditingController();
  final _degreeController = TextEditingController();
  final _fieldController = TextEditingController();
  String? _selectedGradYear;
  String? _selectedEducationLevel;

  int _currentStep = 1;
  bool _isLoading = false;
  File? _avatarFile;
  String? _avatarUrl;
  String _prefillEmail = '';

  late AnimationController _dotController;
  final _supabase = Supabase.instance.client;
  final _authService = AuthService();

  // Skills with translation keys so labels switch language automatically
  final List<Map<String, String>> _skills = [
    {'key': 'skill_welder',      'emoji': '🔧'},
    {'key': 'skill_fitter',      'emoji': '🔩'},
    {'key': 'skill_electrician', 'emoji': '⚡'},
    {'key': 'skill_mason',       'emoji': '🧱'},
    {'key': 'skill_carpenter',   'emoji': '🪚'},
    {'key': 'skill_painter',     'emoji': '🖌️'},
    {'key': 'skill_plumber',     'emoji': '🪠'},
    {'key': 'skill_helper',      'emoji': '👷'},
    {'key': 'skill_supervisor',  'emoji': '📋'},
    {'key': 'skill_driver',      'emoji': '🚗'},
    {'key': 'skill_security',    'emoji': '🛡️'},
    {'key': 'skill_others',      'emoji': '✏️'},
  ];

  // Experience keys
  final List<String> _experienceKeys = [
    'exp_less_1', 'exp_1_2', 'exp_3_5', 'exp_5_10', 'exp_10_plus',
  ];

  // Education level keys
  final List<String> _educationLevelKeys = [
    'edu_none', 'edu_primary', 'edu_middle', 'edu_secondary',
    'edu_higher_secondary', 'edu_iti', 'edu_bachelor', 'edu_master', 'edu_other',
  ];

  final List<String> _gradYears = List.generate(
    40, (i) => (DateTime.now().year - i).toString(),
  );

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
    _prefillEmail = _supabase.auth.currentUser?.email ?? '';
  }

  @override
  void dispose() {
    _dotController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    _ageController.dispose();
    _dobController.dispose();
    _customSkillController.dispose();
    _currentCompanyController.dispose();
    _institutionController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery, imageQuality: 75, maxWidth: 500,
    );
    if (picked != null) setState(() => _avatarFile = File(picked.path));
  }

  Future<String?> _uploadToCloudinary() async {
    if (_avatarFile == null) return null;
    final cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';
    final uploadPreset = dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? '';
    if (cloudName.isEmpty || uploadPreset.isEmpty) {
      throw Exception('Cloudinary env vars not set. Check .env file.');
    }
    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..fields['folder'] = 'midcworker/avatars'
      ..files.add(await http.MultipartFile.fromPath('file', _avatarFile!.path));
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode == 200) {
      return jsonDecode(response.body)['secure_url'] as String;
    }
    throw Exception('Cloudinary upload failed: ${response.body}');
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 22),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 14),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primaryBlue, onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      final age = now.year - picked.year -
          (now.month < picked.month ||
                  (now.month == picked.month && now.day < picked.day)
              ? 1 : 0);
      setState(() {
        _selectedDob = picked;
        _dobController.text =
            '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
        _ageController.text = age.toString();
      });
    }
  }

  void _addCustomSkill() {
    final val = _customSkillController.text.trim();
    if (val.isNotEmpty && !_selectedSkills.contains(val)) {
      setState(() {
        _selectedSkills.add(val);
        _customSkillController.clear();
        _showCustomSkillField = false;
      });
    }
  }

  Future<void> _continueStep1() async {
    if (!_step1Key.currentState!.validate()) return;
    setState(() => _currentStep = 2);
  }

  void _continueStep2() => setState(() => _currentStep = 3);
  void _continueStep3() => setState(() => _currentStep = 4);

  Future<void> _finishSetup({bool skip = false}) async {
    setState(() => _isLoading = true);
    try {
      final userId = _supabase.auth.currentUser!.id;
      if (_avatarFile != null) _avatarUrl = await _uploadToCloudinary();

      await _supabase.from('profiles').upsert({
        'id': userId,
        'full_name':   _nameController.text.trim(),
        'phone':       _phoneController.text.trim(),
        'email':       _prefillEmail,
        'location':    _locationController.text.trim(),
        'bio':         _bioController.text.trim(),
        'dob':         _selectedDob?.toIso8601String(),
        'age':         int.tryParse(_ageController.text.trim()),
        'avatar_url':  _avatarUrl,
        'skills':          List<String>.from(_selectedSkills),
        'experience':      _selectedExperience,
        'current_company': _currentCompanyController.text.trim(),
        'education_level':       skip ? null : _selectedEducationLevel,
        'education_institution': skip ? null : _institutionController.text.trim(),
        'education_degree':      skip ? null : _degreeController.text.trim(),
        'education_field':       skip ? null : _fieldController.text.trim(),
        'education_grad_year':   skip ? null : _selectedGradYear,
        'is_profile_complete': true,
      });

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('failed_save_profile'.tr(namedArgs: {'error': e.toString()}));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, {Color color = AppColors.errorRed}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: color,
        content: Row(children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(msg,
                style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 13,
                    fontWeight: FontWeight.w500, color: Colors.white)),
          ),
        ]),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => SlideTransition(
                  position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                      .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                  child: child,
                ),
                child: _currentStep == 1
                    ? _buildStep1(key: const ValueKey(1))
                    : _currentStep == 2
                        ? _buildStep2(key: const ValueKey(2))
                        : _currentStep == 3
                            ? _buildStep3(key: const ValueKey(3))
                            : _buildStep4(key: const ValueKey(4)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          if (_currentStep > 1)
            GestureDetector(
              onTap: () => setState(() => _currentStep--),
              child: Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                    color: AppColors.primaryBluePale,
                    borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: AppColors.primaryBlue),
              ),
            )
          else
            const SizedBox(width: 38),
          const Spacer(),
          Row(
            children: List.generate(4, (i) {
              final step = i + 1;
              final isActive = step == _currentStep;
              final isDone = step < _currentStep;
              return Row(children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: isActive || isDone ? AppColors.primaryBlue : AppColors.border,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                        : Text('$step',
                            style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isActive ? Colors.white : AppColors.subtitleText)),
                  ),
                ),
                if (i < 3)
                  Container(
                      width: 26, height: 2,
                      color: isDone ? AppColors.primaryBlue : AppColors.border),
              ]);
            }),
          ),
          const Spacer(),
          const SizedBox(width: 38),
        ],
      ),
    );
  }

  // ── STEP 1 ────────────────────────────────────────────────────────────────
  Widget _buildStep1({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _step1Key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _stepTitle('complete_your_profile'.tr(), 'profile_subtitle'.tr()),
            const SizedBox(height: 24),

            GestureDetector(
              onTap: _pickAvatar,
              child: Stack(children: [
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryBluePale,
                    border: Border.all(color: AppColors.primaryBlueLight, width: 2),
                    image: _avatarFile != null
                        ? DecorationImage(image: FileImage(_avatarFile!), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _avatarFile == null
                      ? const Icon(Icons.person_rounded, size: 52, color: AppColors.primaryBlueLight)
                      : null,
                ),
                Positioned(
                  bottom: 2, right: 2,
                  child: Container(
                    width: 30, height: 30,
                    decoration: const BoxDecoration(
                        color: AppColors.primaryBlue, shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt_rounded, size: 16, color: Colors.white),
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 8),
            Text('tap_to_upload'.tr(),
                style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 12, color: AppColors.subtitleText)),

            const SizedBox(height: 24),
            _sectionLabel('basic_information'.tr()),
            const SizedBox(height: 12),

            _buildField(
              controller: _nameController,
              hint: 'enter_full_name'.tr(),
              label: 'full_name'.tr(),
              icon: Icons.person_outline_rounded,
              validator: (v) => v == null || v.isEmpty ? 'please_enter_name'.tr() : null,
            ),
            const SizedBox(height: 14),

            _buildField(
              controller: _phoneController,
              hint: 'enter_phone'.tr(),
              label: 'mobile_number'.tr(),
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              validator: (v) {
                if (v == null || v.isEmpty) return 'please_enter_mobile'.tr();
                if (v.length < 10) return 'enter_valid_10_digit'.tr();
                return null;
              },
            ),
            const SizedBox(height: 14),

            _buildField(
              initialValue: _prefillEmail,
              hint: 'email_address_hint'.tr(),
              label: 'email_address'.tr(),
              icon: Icons.email_outlined,
              enabled: false,
            ),
            const SizedBox(height: 14),

            GestureDetector(
              onTap: _pickDob,
              child: AbsorbPointer(
                child: _buildField(
                  controller: _dobController,
                  hint: 'dob_hint'.tr(),
                  label: 'date_of_birth'.tr(),
                  icon: Icons.cake_outlined,
                  suffix: const Icon(Icons.calendar_month_outlined,
                      size: 20, color: AppColors.primaryBlue),
                  validator: (v) => v == null || v.isEmpty ? 'please_select_dob'.tr() : null,
                ),
              ),
            ),
            const SizedBox(height: 14),

            _buildField(
              controller: _ageController,
              hint: 'age_hint'.tr(),
              label: 'age'.tr(),
              icon: Icons.numbers_rounded,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              validator: (v) {
                if (v == null || v.isEmpty) return 'please_enter_age'.tr();
                final age = int.tryParse(v);
                if (age == null || age < 14 || age > 80) return 'valid_age'.tr();
                return null;
              },
            ),
            const SizedBox(height: 14),

            _buildField(
              controller: _locationController,
              hint: 'location_hint'.tr(),
              label: 'location'.tr(),
              icon: Icons.location_on_outlined,
              suffix: const Icon(Icons.my_location_rounded,
                  size: 20, color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 14),

            _buildField(
              controller: _bioController,
              hint: 'bio_hint'.tr(),
              label: 'short_bio'.tr(),
              icon: Icons.edit_outlined,
              maxLines: 3,
              maxLength: 200,
            ),

            const SizedBox(height: 28),
            _buildPrimaryButton(label: 'continue_btn'.tr(), onTap: _continueStep1),
            const SizedBox(height: 12),
            Text('edit_later'.tr(),
                style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 12, color: AppColors.subtitleText)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ── STEP 2 ────────────────────────────────────────────────────────────────
  Widget _buildStep2({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepTitle('skills_experience'.tr(), 'skills_experience_subtitle'.tr()),
          const SizedBox(height: 24),

          Row(children: [
            Text('skills_label'.tr(),
                style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 15,
                    fontWeight: FontWeight.w600, color: AppColors.headingText)),
            Text('select_all_apply'.tr(),
                style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 13, color: AppColors.subtitleText)),
          ]),
          const SizedBox(height: 12),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.1,
            ),
            itemCount: _skills.length,
            itemBuilder: (_, i) {
              final skillKey = _skills[i]['key']!;
              final label = skillKey.tr(); // translated label
              final isOthers = skillKey == 'skill_others';
              final isSelected = _selectedSkills.contains(skillKey) ||
                  (isOthers && _showCustomSkillField);

              return GestureDetector(
                onTap: () {
                  if (isOthers) {
                    setState(() => _showCustomSkillField = !_showCustomSkillField);
                  } else {
                    setState(() => isSelected
                        ? _selectedSkills.remove(skillKey)
                        : _selectedSkills.add(skillKey));
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryBluePale : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryBlue : AppColors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Stack(children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_skills[i]['emoji']!, style: const TextStyle(fontSize: 26)),
                          const SizedBox(height: 6),
                          Text(label,
                              style: TextStyle(
                                  fontFamily: 'Poppins', fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: isSelected ? AppColors.primaryBlue : AppColors.bodyText)),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Positioned(
                        top: 6, right: 6,
                        child: Container(
                          width: 18, height: 18,
                          decoration: const BoxDecoration(
                              color: AppColors.primaryBlue, shape: BoxShape.circle),
                          child: const Icon(Icons.check_rounded, size: 12, color: Colors.white),
                        ),
                      ),
                  ]),
                ),
              );
            },
          ),

          if (_showCustomSkillField) ...[
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _customSkillController,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.bodyText),
                  decoration: InputDecoration(
                    hintText: 'custom_skill_hint'.tr(),
                    hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.hintText),
                    filled: true, fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _addCustomSkill,
                child: Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                      color: AppColors.primaryBlue, borderRadius: BorderRadius.circular(12)),
                  child: Center(
                    child: Text('add'.tr(),
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                            fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
              ),
            ]),
          ],

          // Custom skill chips (ones not in the predefined list)
          if (_selectedSkills
              .where((s) => !_skills.map((m) => m['key']!).contains(s))
              .isNotEmpty) ...[
            const SizedBox(height: 12),
            _sectionLabel('your_custom_skills'.tr()),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _selectedSkills
                  .where((s) => !_skills.map((m) => m['key']!).contains(s))
                  .map((s) => Chip(
                        label: Text(s,
                            style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                                color: AppColors.primaryBlue)),
                        backgroundColor: AppColors.primaryBluePale,
                        deleteIcon: const Icon(Icons.close, size: 16, color: AppColors.primaryBlue),
                        onDeleted: () => setState(() => _selectedSkills.remove(s)),
                        side: const BorderSide(color: AppColors.primaryBlue),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ))
                  .toList(),
            ),
          ],

          const SizedBox(height: 22),

          Row(children: [
            Text('experience_label'.tr(),
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 15,
                    fontWeight: FontWeight.w600, color: AppColors.headingText)),
            Text('optional_label'.tr(),
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                    color: AppColors.subtitleText)),
          ]),
          const SizedBox(height: 10),
          _buildDropdown(
            value: _selectedExperience,
            hint: 'select_experience'.tr(),
            icon: Icons.calendar_today_outlined,
            items: _experienceKeys.map((k) => k.tr()).toList(),
            onChanged: (v) => setState(() => _selectedExperience = v),
          ),

          const SizedBox(height: 22),
          _sectionLabel('current_last_company'.tr()),
          const SizedBox(height: 10),
          _buildField(
            controller: _currentCompanyController,
            hint: 'company_hint'.tr(),
            label: 'company_name'.tr(),
            icon: Icons.business_outlined,
          ),

          const SizedBox(height: 28),
          _buildPrimaryButton(label: 'continue_btn'.tr(), onTap: _continueStep2),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: () => setState(() => _currentStep = 3),
              child: Text('skip_for_now'.tr(),
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                      fontWeight: FontWeight.w600, color: AppColors.primaryBlue)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── STEP 3 ────────────────────────────────────────────────────────────────
  Widget _buildStep3({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepTitle('education_details'.tr(), 'education_subtitle'.tr()),
          const SizedBox(height: 24),

          _sectionLabel('education_level'.tr()),
          const SizedBox(height: 10),
          _buildDropdown(
            value: _selectedEducationLevel,
            hint: 'select_highest_education'.tr(),
            icon: Icons.school_outlined,
            items: _educationLevelKeys.map((k) => k.tr()).toList(),
            onChanged: (v) => setState(() => _selectedEducationLevel = v),
          ),
          const SizedBox(height: 18),

          _buildField(
            controller: _institutionController,
            hint: 'institution_hint'.tr(),
            label: 'institution_name'.tr(),
            icon: Icons.account_balance_outlined,
          ),
          const SizedBox(height: 14),

          _buildField(
            controller: _degreeController,
            hint: 'degree_hint'.tr(),
            label: 'degree_certificate'.tr(),
            icon: Icons.workspace_premium_outlined,
          ),
          const SizedBox(height: 14),

          _buildField(
            controller: _fieldController,
            hint: 'field_hint'.tr(),
            label: 'field_trade'.tr(),
            icon: Icons.category_outlined,
          ),
          const SizedBox(height: 18),

          _sectionLabel('year_of_passing'.tr()),
          const SizedBox(height: 10),
          _buildDropdown(
            value: _selectedGradYear,
            hint: 'select_year'.tr(),
            icon: Icons.event_outlined,
            items: _gradYears,
            onChanged: (v) => setState(() => _selectedGradYear = v),
          ),

          const SizedBox(height: 28),
          _buildPrimaryButton(label: 'continue_btn'.tr(), onTap: _continueStep3),
          const SizedBox(height: 12),
          Center(
            child: GestureDetector(
              onTap: () => _finishSetup(skip: true),
              child: Text('skip_for_now'.tr(),
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                      fontWeight: FontWeight.w600, color: AppColors.primaryBlue)),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── STEP 4 ────────────────────────────────────────────────────────────────
  Widget _buildStep4({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text('almost_done'.tr(),
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 22,
                  fontWeight: FontWeight.w700, color: AppColors.headingText)),
          const SizedBox(height: 6),
          Text('review_subtitle'.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  color: AppColors.subtitleText)),
          const SizedBox(height: 24),

          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle, color: AppColors.primaryBluePale,
              border: Border.all(color: AppColors.primaryBlueLight, width: 2),
              image: _avatarFile != null
                  ? DecorationImage(image: FileImage(_avatarFile!), fit: BoxFit.cover)
                  : null,
            ),
            child: _avatarFile == null
                ? const Icon(Icons.person_rounded, size: 46, color: AppColors.primaryBlueLight)
                : null,
          ),

          const SizedBox(height: 20),

          _reviewCard('personal_information'.tr(), [
            _reviewRow(Icons.person_outline_rounded, 'name_label'.tr(),
                _nameController.text.trim().isEmpty ? '—' : _nameController.text.trim()),
            _reviewRow(Icons.phone_outlined, 'phone_label'.tr(),
                _phoneController.text.trim().isEmpty ? '—' : _phoneController.text.trim()),
            _reviewRow(Icons.email_outlined, 'email_label'.tr(),
                _prefillEmail.isEmpty ? '—' : _prefillEmail),
            _reviewRow(Icons.cake_outlined, 'dob_label'.tr(),
                _dobController.text.isEmpty ? '—' : _dobController.text),
            _reviewRow(Icons.numbers_rounded, 'age_label'.tr(),
                _ageController.text.isEmpty ? '—' : '${_ageController.text} years'),
            _reviewRow(Icons.location_on_outlined, 'location_label'.tr(),
                _locationController.text.trim().isEmpty ? '—' : _locationController.text.trim()),
          ]),

          const SizedBox(height: 14),

          _reviewCard('work_skills'.tr(), [
            _reviewRow(Icons.handyman_outlined, 'skills_review_label'.tr(),
                _selectedSkills.isEmpty
                    ? '—'
                    : _selectedSkills.map((k) {
                        // show translated label if it's a key, else raw
                        try { return k.tr(); } catch (_) { return k; }
                      }).join(', ')),
            _reviewRow(Icons.calendar_today_outlined, 'experience_review_label'.tr(),
                _selectedExperience ?? '—'),
            _reviewRow(Icons.business_outlined, 'company_review_label'.tr(),
                _currentCompanyController.text.trim().isEmpty
                    ? '—' : _currentCompanyController.text.trim()),
          ]),

          const SizedBox(height: 14),

          _reviewCard('education'.tr(), [
            _reviewRow(Icons.school_outlined, 'level_label'.tr(), _selectedEducationLevel ?? '—'),
            _reviewRow(Icons.account_balance_outlined, 'institution_label'.tr(),
                _institutionController.text.trim().isEmpty ? '—' : _institutionController.text.trim()),
            _reviewRow(Icons.workspace_premium_outlined, 'degree_label'.tr(),
                _degreeController.text.trim().isEmpty ? '—' : _degreeController.text.trim()),
            _reviewRow(Icons.category_outlined, 'field_label'.tr(),
                _fieldController.text.trim().isEmpty ? '—' : _fieldController.text.trim()),
            _reviewRow(Icons.event_outlined, 'year_passing_label'.tr(), _selectedGradYear ?? '—'),
          ]),

          const SizedBox(height: 28),

          _isLoading
              ? _buildDotLoader()
              : _buildPrimaryButton(label: 'start_working'.tr(), onTap: () => _finishSetup()),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── Shared widgets ────────────────────────────────────────────────────────

  Widget _stepTitle(String title, String subtitle) {
    return Column(children: [
      Text(title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 22,
              fontWeight: FontWeight.w700, color: AppColors.headingText)),
      const SizedBox(height: 6),
      Text(subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
              color: AppColors.subtitleText, height: 1.5)),
    ]);
  }

  Widget _sectionLabel(String label) {
    return Text(label,
        style: const TextStyle(fontFamily: 'Poppins', fontSize: 15,
            fontWeight: FontWeight.w600, color: AppColors.headingText));
  }

  Widget _buildField({
    TextEditingController? controller,
    String? initialValue,
    required String hint,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    bool enabled = true,
    Widget? suffix,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      enabled: enabled,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      maxLines: maxLines,
      maxLength: maxLength,
      style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.bodyText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.subtitleText),
        hintText: hint,
        hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.hintText),
        prefixIcon: Icon(icon, size: 20, color: AppColors.subtitleText),
        suffixIcon: suffix,
        filled: true,
        fillColor: enabled ? Colors.white : AppColors.cardSurface,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border)),
        disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.errorRed)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.errorRed, width: 1.5)),
        errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11.5, color: AppColors.errorRed),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required IconData icon,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border)),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.subtitleText),
          hint: Row(children: [
            Icon(icon, size: 18, color: AppColors.subtitleText),
            const SizedBox(width: 10),
            Text(hint,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.hintText)),
          ]),
          items: items
              .map((e) => DropdownMenuItem(
                    value: e,
                    child: Text(e,
                        style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                            color: AppColors.bodyText)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity, height: 55,
        decoration: AppColors.gradientButton(),
        child: Center(
          child: Text(label,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 16,
                  fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildDotLoader() {
    return AnimatedBuilder(
      animation: _dotController,
      builder: (_, __) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) {
          final t = ((_dotController.value - i * 0.25) % 1.0);
          final scale = 0.5 + 0.5 * (1 - (2 * t - 1).abs());
          return Transform.scale(
            scale: scale,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 10, height: 10,
              decoration: const BoxDecoration(
                  color: AppColors.primaryBlue, shape: BoxShape.circle),
            ),
          );
        }),
      ),
    );
  }

  Widget _reviewCard(String title, List<Widget> rows) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13,
                  fontWeight: FontWeight.w600, color: AppColors.primaryBlue)),
          const SizedBox(height: 8),
          ...rows.expand((w) => [
                w,
                if (w != rows.last) const Divider(color: AppColors.divider, height: 1),
              ]),
        ],
      ),
    );
  }

  Widget _reviewRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.primaryBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 11,
                        color: AppColors.subtitleText)),
                Text(value,
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 14,
                        fontWeight: FontWeight.w500, color: AppColors.bodyText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}