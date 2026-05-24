import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:midcworker/helpers/app_colors.dart';

class EditPersonalInfoScreen extends StatefulWidget {
  final Map<String, dynamic> profile;
  const EditPersonalInfoScreen({super.key, required this.profile});

  @override
  State<EditPersonalInfoScreen> createState() => _EditPersonalInfoScreenState();
}

class _EditPersonalInfoScreenState extends State<EditPersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _bioController;
  late TextEditingController _ageController;
  late TextEditingController _dobController;
  DateTime? _selectedDob;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameController = TextEditingController(text: p['full_name'] ?? '');
    _phoneController = TextEditingController(text: p['phone'] ?? '');
    _locationController = TextEditingController(text: p['location'] ?? '');
    _bioController = TextEditingController(text: p['bio'] ?? '');
    _ageController = TextEditingController(text: p['age']?.toString() ?? '');
    _dobController = TextEditingController(
      text: p['dob'] != null ? _formatDateSafe(p['dob']) : '',
    );
    _selectedDob = p['dob'] != null ? DateTime.tryParse(p['dob']) : null;
  }

  String _formatDateSafe(dynamic iso) {
    try {
      final d = DateTime.parse(iso as String);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (_) {
      return '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    _ageController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(now.year - 22),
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
      final age = now.year - picked.year - ((now.month < picked.month || (now.month == picked.month && now.day < picked.day)) ? 1 : 0);
      setState(() {
        _selectedDob = picked;
        _dobController.text = '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
        _ageController.text = age.toString();
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final userId = _supabase.auth.currentUser!.id;
      final Map<String, dynamic> payload = {
        'full_name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'location': _locationController.text.trim(),
        'bio': _bioController.text.trim(),
        'age': int.tryParse(_ageController.text.trim()),
        'dob': _selectedDob?.toIso8601String(),
      };

      // Remove nulls so we don't overwrite with null unintentionally
      payload.removeWhere((key, value) => value == null);

      await _supabase.from('profiles').update(payload).eq('id', userId);

      // Return updated profile map to caller (merge with original)
      final updatedProfile = Map<String, dynamic>.from(widget.profile);
      updatedProfile.addAll(payload);

      if (!mounted) return;
      Navigator.pop(context, updatedProfile);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('failed_save_profile'.tr(namedArgs: {'error': e.toString()})),
        backgroundColor: AppColors.errorRed,
      ));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('personal_information'.tr(), style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
      ),
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildField(
                  controller: _nameController,
                  label: 'full_name'.tr(),
                  hint: 'enter_full_name'.tr(),
                  icon: Icons.person_outline_rounded,
                  validator: (v) => v == null || v.trim().isEmpty ? 'please_enter_name'.tr() : null,
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _phoneController,
                  label: 'mobile_number'.tr(),
                  hint: 'enter_phone'.tr(),
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'please_enter_mobile'.tr();
                    if (v.length < 10) return 'enter_valid_10_digit'.tr();
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: _pickDob,
                  child: AbsorbPointer(
                    child: _buildField(
                      controller: _dobController,
                      label: 'date_of_birth'.tr(),
                      hint: 'dob_hint'.tr(),
                      icon: Icons.cake_outlined,
                      suffix: const Icon(Icons.calendar_month_outlined, size: 20, color: AppColors.primaryBlue),
                      validator: (v) => v == null || v.isEmpty ? 'please_select_dob'.tr() : null,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _ageController,
                  label: 'age'.tr(),
                  hint: 'age_hint'.tr(),
                  icon: Icons.numbers_rounded,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'please_enter_age'.tr();
                    final age = int.tryParse(v);
                    if (age == null || age < 14 || age > 80) return 'valid_age'.tr();
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _locationController,
                  label: 'location'.tr(),
                  hint: 'location_hint'.tr(),
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 12),
                _buildField(
                  controller: _bioController,
                  label: 'short_bio'.tr(),
                  hint: 'bio_hint'.tr(),
                  icon: Icons.edit_outlined,
                  maxLines: 4,
                  maxLength: 200,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text('save'.tr(), style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text('cancel'.tr(), style: const TextStyle(fontFamily: 'Poppins', fontSize: 15, color: AppColors.bodyText)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffix,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    int maxLines = 1,
    int? maxLength,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.subtitleText)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          maxLines: maxLines,
          maxLength: maxLength,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.bodyText),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.hintText),
            filled: true,
            fillColor: Colors.white,
            prefixIcon: Icon(icon, color: AppColors.primaryBlue),
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
          ),
        ),
      ],
    );
  }
}
