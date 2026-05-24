import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:midcworker/helpers/app_colors.dart';

class EditEducationScreen extends StatefulWidget {
  final Map<String, dynamic>? initial;
  const EditEducationScreen({super.key, this.initial});

  @override
  State<EditEducationScreen> createState() => _EditEducationScreenState();
}

class _EditEducationScreenState extends State<EditEducationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;

  late TextEditingController _institutionController;
  late TextEditingController _degreeController;
  late TextEditingController _fieldController;
  String? _selectedGradYear;
  String? _selectedEducationLevel;
  bool _isSaving = false;

  final List<String> _educationLevelKeys = [
    'edu_none', 'edu_primary', 'edu_middle', 'edu_secondary',
    'edu_higher_secondary', 'edu_iti', 'edu_bachelor', 'edu_master', 'edu_other',
  ];

  final List<String> _gradYears = List.generate(40, (i) => (DateTime.now().year - i).toString());

  @override
  void initState() {
    super.initState();
    final init = widget.initial ?? {};
    _institutionController = TextEditingController(text: init['education_institution'] ?? '');
    _degreeController = TextEditingController(text: init['education_degree'] ?? '');
    _fieldController = TextEditingController(text: init['education_field'] ?? '');
    _selectedGradYear = init['education_grad_year']?.toString();
    _selectedEducationLevel = init['education_level']?.toString();
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final userId = _supabase.auth.currentUser!.id;
      final payload = {
        'education_level': _selectedEducationLevel,
        'education_institution': _institutionController.text.trim(),
        'education_degree': _degreeController.text.trim(),
        'education_field': _fieldController.text.trim(),
        'education_grad_year': _selectedGradYear,
      }..removeWhere((k, v) => v == null || (v.isEmpty));

      await _supabase.from('profiles').update(payload).eq('id', userId);

      final updated = Map<String, dynamic>.from(widget.initial ?? {});
      updated.addAll(payload);

      if (!mounted) return;
      Navigator.pop(context, updated);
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

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required void Function(String?) onChanged,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(hint, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.subtitleText)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButtonFormField<String>(
            initialValue: value,
            items: items.map((i) => DropdownMenuItem(value: i, child: Text(i.tr(), style: const TextStyle(fontFamily: 'Poppins')))).toList(),
            onChanged: onChanged,
            decoration: const InputDecoration(border: InputBorder.none, prefixIcon: null, contentPadding: EdgeInsets.zero),
            validator: (v) => null,
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.subtitleText)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontFamily: 'Poppins', fontSize: 14, color: AppColors.bodyText),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.hintText),
            filled: true,
            fillColor: Colors.white,
            prefixIcon: Icon(icon, color: AppColors.primaryBlue),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
          ),
          validator: (v) => null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('education_details'.tr(), style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primaryBlue,
        elevation: 0,
      ),
      backgroundColor: AppColors.bgTop,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildDropdown(
                        value: _selectedEducationLevel,
                        hint: 'education_level'.tr(),
                        items: _educationLevelKeys,
                        onChanged: (v) => setState(() => _selectedEducationLevel = v),
                        icon: Icons.school_outlined,
                      ),
                      const SizedBox(height: 12),
                      _buildField(
                        controller: _institutionController,
                        label: 'institution_name'.tr(),
                        hint: 'institution_hint'.tr(),
                        icon: Icons.account_balance_outlined,
                      ),
                      const SizedBox(height: 12),
                      _buildField(
                        controller: _degreeController,
                        label: 'degree_certificate'.tr(),
                        hint: 'degree_hint'.tr(),
                        icon: Icons.workspace_premium_outlined,
                      ),
                      const SizedBox(height: 12),
                      _buildField(
                        controller: _fieldController,
                        label: 'field_trade'.tr(),
                        hint: 'field_hint'.tr(),
                        icon: Icons.category_outlined,
                      ),
                      const SizedBox(height: 12),
                      _buildDropdown(
                        value: _selectedGradYear,
                        hint: 'year_of_passing'.tr(),
                        items: _gradYears,
                        onChanged: (v) => setState(() => _selectedGradYear = v),
                        icon: Icons.event_outlined,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _isSaving ? null : _save,
                      child: Container(
                        height: 52,
                        decoration: AppColors.gradientButton(radius: 12),
                        child: Center(
                          child: _isSaving
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.2))
                              : Text('save'.tr(), style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.white,
                      ),
                      child: Text('cancel'.tr(), style: const TextStyle(fontFamily: 'Poppins', fontSize: 15, color: AppColors.bodyText)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
