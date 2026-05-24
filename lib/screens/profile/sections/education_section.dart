import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:midcworker/screens/home/widgets/dot_loader.dart';
import 'package:midcworker/screens/profile/edit/education_section_edit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:midcworker/helpers/app_colors.dart';

class EducationSection extends StatefulWidget {
  const EducationSection({super.key});

  @override
  State<EducationSection> createState() => _EducationSectionState();
}

class _EducationSectionState extends State<EducationSection> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      final userId = _supabase.auth.currentUser!.id;
      final data = await _supabase.from('profiles').select().eq('id', userId).maybeSingle();
      if (mounted) setState(() { _profile = data; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openEdit() async {
    final current = {
      'education_level': _profile?['education_level'],
      'education_institution': _profile?['education_institution'],
      'education_degree': _profile?['education_degree'],
      'education_field': _profile?['education_field'],
      'education_grad_year': _profile?['education_grad_year'],
    };
    final result = await Navigator.push<Map<String, dynamic>?>(
      context,
      MaterialPageRoute(builder: (_) => EditEducationScreen(initial: current)),
    );
    if (result != null) {
      // merge and refresh local state
      final updated = Map<String, dynamic>.from(_profile ?? {});
      updated.addAll(result);
      setState(() => _profile = updated);
    } else {
      await _loadProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: DotLoader());

    final level = _profile?['education_level'] ?? '—';
    final institution = _profile?['education_institution'] ?? '—';
    final degree = _profile?['education_degree'] ?? '—';
    final field = _profile?['education_field'] ?? '—';
    final year = _profile?['education_grad_year'] ?? '—';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Row(
            children: [
              Text('education'.tr(),
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.headingText)),
              const Spacer(),
              TextButton(
                onPressed: _openEdit,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  backgroundColor: AppColors.primaryBluePale,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text('edit'.tr(),
                    style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primaryBlue)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // education details
          _rowLabelValue('education_level'.tr(), level),
          const SizedBox(height: 10),
          _rowLabelValue('institution_name'.tr(), institution),
          const SizedBox(height: 10),
          _rowLabelValue('degree_certificate'.tr(), degree),
          const SizedBox(height: 10),
          _rowLabelValue('field_trade'.tr(), field),
          const SizedBox(height: 10),
          _rowLabelValue('year_of_passing'.tr(), year),
        ],
      ),
    );
  }

  Widget _rowLabelValue(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, color: AppColors.subtitleText)),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontFamily: 'Poppins', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.bodyText)),
        ),
      ],
    );
  }
}
