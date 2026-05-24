import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:midcworker/helpers/app_colors.dart';
import 'package:midcworker/screens/home/widgets/dot_loader.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  PROFILE SCREEN  (root)
// ─────────────────────────────────────────────────────────────────────────────

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final userId = _supabase.auth.currentUser!.id;
      final data =
          await _supabase.from('profiles').select().eq('id', userId).single();
      if (mounted) setState(() { _profile = data; _isLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _translateSkillKey(String key) {
    try { return key.tr(); } catch (_) { return key; }
  }

  String _fmt(dynamic val) => val?.toString() ?? '0';

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: AppColors.cardWhite,
        title: Text(
          'logout_confirm_title'.tr(),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            color: AppColors.headingText,
          ),
        ),
        content: Text(
          'logout_confirm_body'.tr(),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: AppColors.bodyText,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'cancel'.tr(),
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.subtitleText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'logout'.tr(),
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.errorRed,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _supabase.auth.signOut();
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.bgTop,
        body: Center(child: DotLoader(color: AppColors.successGreen)),
      );
    }

    final name     = _profile?['full_name'] ?? '—';
    final avatar   = _profile?['avatar_url'] as String?;
    final location = _profile?['location'] ?? '';
    final skills   = _profile?['skills'] as List? ?? [];
    final role     = skills.isNotEmpty
        ? _translateSkillKey(skills.first as String)
        : '—';

    return Scaffold(
      backgroundColor: AppColors.bgTop,
      body: CustomScrollView(
        slivers: [
          // ── Arc header ──────────────────────────────────────────
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Blue arc
                ClipPath(
                  clipper: _ArcClipper(),
                  child: Container(
                    height: 250,
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                    ),
                  ),
                ),

                // Settings button
                Positioned(
                  top: 52,
                  right: 16,
                  child: _IconButton(
                    icon: Icons.settings_outlined,
                    onTap: () => Navigator.push(
                      context,
                      _slide(const SettingsScreen()),
                    ),
                  ),
                ),

                // Avatar + identity
                Positioned(
                  top: 58,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      // Avatar
                      GestureDetector(
                        onTap: () => _showSnackBar('avatar_change_coming'.tr()),
                        child: Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryBlue.withOpacity(0.2),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 45,
                            backgroundColor: AppColors.primaryBluePale,
                            backgroundImage:
                                avatar != null ? NetworkImage(avatar) : null,
                            child: avatar == null
                                ? const Icon(Icons.person_rounded,
                                    size: 46,
                                    color: AppColors.primaryBlueLight)
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Name + verified badge
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.headingText,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded,
                              color: AppColors.primaryBlue, size: 20),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Role
                      Text(
                        role,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          color: AppColors.accentOrange,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      // Location
                      if (location.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.location_on_outlined,
                                size: 14,
                                color: AppColors.accentOrange),
                            const SizedBox(width: 2),
                            Text(
                              location,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: AppColors.accentOrange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // Spacer so content starts below avatar
                const SizedBox(height: 320),
              ],
            ),
          ),

          // ── Body ────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Stats row
                  _StatsRow(
                    views: _fmt(_profile?['profile_views']),
                    apps:  _fmt(_profile?['application_count']),
                    saved: _fmt(_profile?['saved_jobs_count']),
                    onAppsTap: () => Navigator.push(
                        context, _slide(ApplicationsScreen(profile: _profile))),
                    onSavedTap: () => Navigator.push(
                        context, _slide(SavedJobsScreen(profile: _profile))),
                  ),
                  const SizedBox(height: 20),

                  // Profile section
                  _MenuSection(
                    title: 'profile_section'.tr(),
                    items: [
                      _MenuItem(
                        icon: Icons.person_outline_rounded,
                        label: 'profile_view'.tr(),
                        badge: '',
                        onTap: () => Navigator.push(
                            context, _slide(PersonalInfoScreen(profile: _profile, onSaved: _loadProfile))),
                      ),
                      _MenuItem(
                        icon: Icons.description_outlined,
                        label: 'applications'.tr(),
                        badge: _fmt(_profile?['application_count']),
                        onTap: () => Navigator.push(
                            context, _slide(ApplicationsScreen(profile: _profile))),
                      ),
                      _MenuItem(
                        icon: Icons.bookmark_border_rounded,
                        label: 'saved_jobs'.tr(),
                        badge: _fmt(_profile?['saved_jobs_count']),
                        onTap: () => Navigator.push(
                            context, _slide(SavedJobsScreen(profile: _profile))),
                      ),
                      _MenuItem(
                        icon: Icons.work_outline_rounded,
                        label: 'posted_jobs'.tr(),
                        badge: _fmt(_profile?['posted_jobs_count']),
                        onTap: () => Navigator.push(
                            context, _slide(PostedJobsScreen(profile: _profile))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Account section
                  _MenuSection(
                    title: 'account_section'.tr(),
                    items: [
                      _MenuItem(
                        icon: Icons.person_outline_rounded,
                        label: 'personal_information'.tr(),
                        badge: '',
                        onTap: () => Navigator.push(
                            context, _slide(PersonalInfoScreen(profile: _profile, onSaved: _loadProfile))),
                      ),
                      _MenuItem(
                        icon: Icons.handyman_outlined,
                        label: 'skills'.tr(),
                        badge: '',
                        onTap: () => Navigator.push(
                            context, _slide(SkillsScreen(profile: _profile, onSaved: _loadProfile))),
                      ),
                      _MenuItem(
                        icon: Icons.work_history_outlined,
                        label: 'work_experience'.tr(),
                        badge: '',
                        onTap: () => Navigator.push(
                            context, _slide(WorkExperienceScreen(profile: _profile, onSaved: _loadProfile))),
                      ),
                      _MenuItem(
                        icon: Icons.school_outlined,
                        label: 'education'.tr(),
                        badge: '',
                        onTap: () => Navigator.push(
                            context, _slide(EducationScreen(profile: _profile, onSaved: _loadProfile))),
                      ),
                      _MenuItem(
                        icon: Icons.folder_outlined,
                        label: 'documents'.tr(),
                        badge: '',
                        onTap: () => Navigator.push(
                            context, _slide(DocumentsScreen(profile: _profile))),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Logout
                  GestureDetector(
                    onTap: _logout,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: AppColors.errorRedPale,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.errorRedLight),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.logout_rounded,
                              color: AppColors.errorRed, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            'logout'.tr(),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.errorRed,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: AppColors.primaryBlue,
        content: Text(msg,
            style: const TextStyle(
                fontFamily: 'Poppins', fontSize: 13, color: Colors.white)),
      ));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  PERSONAL INFO SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class PersonalInfoScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  final VoidCallback? onSaved;
  const PersonalInfoScreen({super.key, this.profile, this.onSaved});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final _supabase = Supabase.instance.client;
  final _formKey  = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _bioCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _nameCtrl     = TextEditingController(text: p?['full_name'] ?? '');
    _phoneCtrl    = TextEditingController(text: p?['phone'] ?? '');
    _locationCtrl = TextEditingController(text: p?['location'] ?? '');
    _bioCtrl      = TextEditingController(text: p?['bio'] ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose();
    _locationCtrl.dispose(); _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final uid = _supabase.auth.currentUser!.id;
      await _supabase.from('profiles').update({
        'full_name': _nameCtrl.text.trim(),
        'phone':     _phoneCtrl.text.trim(),
        'location':  _locationCtrl.text.trim(),
        'bio':       _bioCtrl.text.trim(),
      }).eq('id', uid);
      widget.onSaved?.call();
      if (mounted) {
        _showSuccess('profile_saved'.tr());
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) _showError('save_failed'.tr(namedArgs: {'error': e.toString()}));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: _buildAppBar('personal_information'.tr()),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── View card ──────────────────────────────────────────
            _SectionCard(
              title: 'current_details'.tr(),
              children: [
                _InfoTile(Icons.person_outline_rounded, 'name_label'.tr(),
                    widget.profile?['full_name'] ?? '—'),
                _InfoTile(Icons.phone_outlined, 'phone_label'.tr(),
                    widget.profile?['phone'] ?? '—'),
                _InfoTile(Icons.email_outlined, 'email_label'.tr(),
                    widget.profile?['email'] ?? '—'),
                _InfoTile(Icons.location_on_outlined, 'location_label'.tr(),
                    widget.profile?['location'] ?? '—'),
              ],
            ),
            const SizedBox(height: 20),

            // ── Edit form ──────────────────────────────────────────
            _SectionCard(
              title: 'edit_details'.tr(),
              children: [
                _BuildField(
                  controller: _nameCtrl,
                  label: 'full_name'.tr(),
                  hint: 'enter_full_name'.tr(),
                  icon: Icons.person_outline_rounded,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'please_enter_name'.tr() : null,
                ),
                const SizedBox(height: 14),
                _BuildField(
                  controller: _phoneCtrl,
                  label: 'mobile_number'.tr(),
                  hint: 'enter_phone'.tr(),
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
                _BuildField(
                  controller: _locationCtrl,
                  label: 'location'.tr(),
                  hint: 'location_hint'.tr(),
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 14),
                _BuildField(
                  controller: _bioCtrl,
                  label: 'short_bio'.tr(),
                  hint: 'bio_hint'.tr(),
                  icon: Icons.edit_outlined,
                  maxLines: 3,
                  maxLength: 200,
                ),
              ],
            ),
            const SizedBox(height: 24),

            _saving
                ? const Center(child: DotLoader(color: AppColors.primaryBlue))
                : _PrimaryButton(label: 'save_changes'.tr(), onTap: _save),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.successGreen,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Row(children: [
        const Icon(Icons.check_circle_outline, color: Colors.white),
        const SizedBox(width: 10),
        Text(msg, style: const TextStyle(fontFamily: 'Poppins', color: Colors.white)),
      ]),
    ));
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.errorRed,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      content: Row(children: [
        const Icon(Icons.error_outline, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(child: Text(msg,
            style: const TextStyle(fontFamily: 'Poppins', color: Colors.white))),
      ]),
    ));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SKILLS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class SkillsScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  final VoidCallback? onSaved;
  const SkillsScreen({super.key, this.profile, this.onSaved});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  final _supabase = Supabase.instance.client;
  final _customCtrl = TextEditingController();
  late List<String> _selectedSkills;
  bool _saving = false;

  final List<Map<String, String>> _allSkills = [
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

  @override
  void initState() {
    super.initState();
    final raw = widget.profile?['skills'];
    _selectedSkills = raw != null ? List<String>.from(raw as List) : [];
  }

  @override
  void dispose() { _customCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final uid = _supabase.auth.currentUser!.id;
      await _supabase.from('profiles').update({'skills': _selectedSkills}).eq('id', uid);
      widget.onSaved?.call();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _addCustomSkill() {
    final val = _customCtrl.text.trim();
    if (val.isNotEmpty && !_selectedSkills.contains(val)) {
      setState(() { _selectedSkills.add(val); _customCtrl.clear(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: _buildAppBar('skills'.tr()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('select_all_apply'.tr(),
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.subtitleText)),
          const SizedBox(height: 14),

          // Grid of preset skills
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.05,
            ),
            itemCount: _allSkills.length,
            itemBuilder: (_, i) {
              final key   = _allSkills[i]['key']!;
              final emoji = _allSkills[i]['emoji']!;
              String label;
              try { label = key.tr(); } catch (_) { label = key; }
              final selected = _selectedSkills.contains(key);
              return GestureDetector(
                onTap: () => setState(() =>
                    selected ? _selectedSkills.remove(key) : _selectedSkills.add(key)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primaryBluePale : AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? AppColors.primaryBlue : AppColors.border,
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Stack(children: [
                    Center(child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 26)),
                        const SizedBox(height: 6),
                        Text(label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: selected
                                  ? AppColors.primaryBlue
                                  : AppColors.bodyText,
                            )),
                      ],
                    )),
                    if (selected)
                      Positioned(
                        top: 6, right: 6,
                        child: Container(
                          width: 18, height: 18,
                          decoration: const BoxDecoration(
                              color: AppColors.primaryBlue,
                              shape: BoxShape.circle),
                          child: const Icon(Icons.check_rounded,
                              size: 11, color: Colors.white),
                        ),
                      ),
                  ]),
                ),
              );
            },
          ),
          const SizedBox(height: 18),

          // Custom skill input
          Row(children: [
            Expanded(
              child: TextField(
                controller: _customCtrl,
                style: const TextStyle(
                    fontFamily: 'Poppins', fontSize: 14, color: AppColors.bodyText),
                onSubmitted: (_) => _addCustomSkill(),
                decoration: InputDecoration(
                  hintText: 'custom_skill_hint'.tr(),
                  hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.hintText),
                  filled: true,
                  fillColor: AppColors.cardWhite,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border)),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: AppColors.primaryBlue, width: 1.5)),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: _addCustomSkill,
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text('add'.tr(),
                      style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                ),
              ),
            ),
          ]),

          // Custom skill chips
          if (_selectedSkills
              .where((s) => !_allSkills.map((m) => m['key']!).contains(s))
              .isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('your_custom_skills'.tr(),
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.headingText)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _selectedSkills
                  .where((s) => !_allSkills.map((m) => m['key']!).contains(s))
                  .map((s) => Chip(
                        label: Text(s,
                            style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: AppColors.primaryBlue)),
                        backgroundColor: AppColors.primaryBluePale,
                        deleteIcon: const Icon(Icons.close,
                            size: 16, color: AppColors.primaryBlue),
                        onDeleted: () =>
                            setState(() => _selectedSkills.remove(s)),
                        side: const BorderSide(color: AppColors.primaryBlue),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ))
                  .toList(),
            ),
          ],

          const SizedBox(height: 28),
          _saving
              ? const Center(child: DotLoader(color: AppColors.primaryBlue))
              : _PrimaryButton(label: 'save_skills'.tr(), onTap: _save),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  WORK EXPERIENCE SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class WorkExperienceScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  final VoidCallback? onSaved;
  const WorkExperienceScreen({super.key, this.profile, this.onSaved});

  @override
  State<WorkExperienceScreen> createState() => _WorkExperienceScreenState();
}

class _WorkExperienceScreenState extends State<WorkExperienceScreen> {
  final _supabase = Supabase.instance.client;
  late final TextEditingController _companyCtrl;
  String? _selectedExperience;
  bool _saving = false;

  final List<String> _expKeys = [
    'exp_less_1', 'exp_1_2', 'exp_3_5', 'exp_5_10', 'exp_10_plus',
  ];

  @override
  void initState() {
    super.initState();
    _companyCtrl = TextEditingController(
        text: widget.profile?['current_company'] ?? '');
    _selectedExperience = widget.profile?['experience'];
  }

  @override
  void dispose() { _companyCtrl.dispose(); super.dispose(); }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final uid = _supabase.auth.currentUser!.id;
      await _supabase.from('profiles').update({
        'current_company': _companyCtrl.text.trim(),
        'experience':      _selectedExperience,
      }).eq('id', uid);
      widget.onSaved?.call();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: _buildAppBar('work_experience'.tr()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // View card
          _SectionCard(
            title: 'current_details'.tr(),
            children: [
              _InfoTile(Icons.business_outlined, 'company_label'.tr(),
                  widget.profile?['current_company'] ?? '—'),
              _InfoTile(Icons.calendar_today_outlined, 'experience_label'.tr(),
                  _selectedExperience != null
                      ? _tryTr(_selectedExperience!)
                      : '—'),
            ],
          ),
          const SizedBox(height: 20),

          // Edit form
          _SectionCard(
            title: 'edit_details'.tr(),
            children: [
              _BuildField(
                controller: _companyCtrl,
                label: 'company_name'.tr(),
                hint: 'company_hint'.tr(),
                icon: Icons.business_outlined,
              ),
              const SizedBox(height: 14),
              Text('experience_label'.tr(),
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.subtitleText)),
              const SizedBox(height: 8),
              _DropdownField(
                value: _selectedExperience,
                hint: 'select_experience'.tr(),
                icon: Icons.calendar_today_outlined,
                keys: _expKeys,
                onChanged: (v) => setState(() => _selectedExperience = v),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _saving
              ? const Center(child: DotLoader(color: AppColors.primaryBlue))
              : _PrimaryButton(label: 'save_changes'.tr(), onTap: _save),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  EDUCATION SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class EducationScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  final VoidCallback? onSaved;
  const EducationScreen({super.key, this.profile, this.onSaved});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  final _supabase = Supabase.instance.client;
  late final TextEditingController _institutionCtrl;
  late final TextEditingController _degreeCtrl;
  late final TextEditingController _fieldCtrl;
  String? _selectedLevel;
  String? _selectedYear;
  bool _saving = false;

  final List<String> _levelKeys = [
    'edu_none', 'edu_primary', 'edu_middle', 'edu_secondary',
    'edu_higher_secondary', 'edu_iti', 'edu_bachelor', 'edu_master', 'edu_other',
  ];
  final List<String> _years =
      List.generate(40, (i) => (DateTime.now().year - i).toString());

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _institutionCtrl = TextEditingController(text: p?['education_institution'] ?? '');
    _degreeCtrl      = TextEditingController(text: p?['education_degree'] ?? '');
    _fieldCtrl       = TextEditingController(text: p?['education_field'] ?? '');
    _selectedLevel   = p?['education_level'];
    _selectedYear    = p?['education_grad_year'];
  }

  @override
  void dispose() {
    _institutionCtrl.dispose(); _degreeCtrl.dispose(); _fieldCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final uid = _supabase.auth.currentUser!.id;
      await _supabase.from('profiles').update({
        'education_level':       _selectedLevel,
        'education_institution': _institutionCtrl.text.trim(),
        'education_degree':      _degreeCtrl.text.trim(),
        'education_field':       _fieldCtrl.text.trim(),
        'education_grad_year':   _selectedYear,
      }).eq('id', uid);
      widget.onSaved?.call();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: _buildAppBar('education'.tr()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            title: 'current_details'.tr(),
            children: [
              _InfoTile(Icons.school_outlined, 'education_level'.tr(),
                  _selectedLevel != null ? _tryTr(_selectedLevel!) : '—'),
              _InfoTile(Icons.account_balance_outlined, 'institution_name'.tr(),
                  widget.profile?['education_institution'] ?? '—'),
              _InfoTile(Icons.workspace_premium_outlined, 'degree_certificate'.tr(),
                  widget.profile?['education_degree'] ?? '—'),
              _InfoTile(Icons.event_outlined, 'year_of_passing'.tr(),
                  widget.profile?['education_grad_year'] ?? '—'),
            ],
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'edit_details'.tr(),
            children: [
              Text('education_level'.tr(),
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.subtitleText)),
              const SizedBox(height: 8),
              _DropdownField(
                value: _selectedLevel,
                hint: 'select_highest_education'.tr(),
                icon: Icons.school_outlined,
                keys: _levelKeys,
                onChanged: (v) => setState(() => _selectedLevel = v),
              ),
              const SizedBox(height: 14),
              _BuildField(
                controller: _institutionCtrl,
                label: 'institution_name'.tr(),
                hint: 'institution_hint'.tr(),
                icon: Icons.account_balance_outlined,
              ),
              const SizedBox(height: 14),
              _BuildField(
                controller: _degreeCtrl,
                label: 'degree_certificate'.tr(),
                hint: 'degree_hint'.tr(),
                icon: Icons.workspace_premium_outlined,
              ),
              const SizedBox(height: 14),
              _BuildField(
                controller: _fieldCtrl,
                label: 'field_trade'.tr(),
                hint: 'field_hint'.tr(),
                icon: Icons.category_outlined,
              ),
              const SizedBox(height: 14),
              Text('year_of_passing'.tr(),
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.subtitleText)),
              const SizedBox(height: 8),
              _DropdownField(
                value: _selectedYear,
                hint: 'select_year'.tr(),
                icon: Icons.event_outlined,
                keys: _years,
                onChanged: (v) => setState(() => _selectedYear = v),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _saving
              ? const Center(child: DotLoader(color: AppColors.primaryBlue))
              : _PrimaryButton(label: 'save_changes'.tr(), onTap: _save),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  DOCUMENTS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class DocumentsScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const DocumentsScreen({super.key, this.profile});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  // In a real app, fetch documents from Supabase storage bucket.
  // Here we show uploaded doc list with delete support.
  final List<Map<String, String>> _docs = [
    {'name': 'ITI_Certificate.pdf',     'type': 'Certificate'},
    {'name': 'Aadhaar_Card.pdf',        'type': 'ID Proof'},
    {'name': 'Resume_2024.pdf',         'type': 'Resume'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: _buildAppBar('documents'.tr()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('uploaded_documents'.tr(),
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.headingText)),
          const SizedBox(height: 12),

          ..._docs.asMap().entries.map((e) {
            final i   = e.key;
            final doc = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBluePale,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.description_outlined,
                      color: AppColors.primaryBlue, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(doc['name']!,
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.bodyText)),
                    Text(doc['type']!,
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: AppColors.subtitleText)),
                  ],
                )),
                IconButton(
                  onPressed: () => setState(() => _docs.removeAt(i)),
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.errorRed, size: 20),
                  tooltip: 'delete'.tr(),
                ),
              ]),
            );
          }),

          const SizedBox(height: 8),
          // Upload button
          GestureDetector(
            onTap: () {
              // TODO: implement file pick & upload to Supabase storage
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                margin:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                content: Text('upload_coming_soon'.tr(),
                    style: const TextStyle(
                        fontFamily: 'Poppins', color: Colors.white)),
              ));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primaryBlue),
                borderRadius: BorderRadius.circular(14),
                color: AppColors.primaryBluePale,
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.upload_file_outlined,
                    color: AppColors.primaryBlue, size: 20),
                const SizedBox(width: 10),
                Text('upload_document'.tr(),
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryBlue)),
              ]),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  APPLICATIONS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class ApplicationsScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const ApplicationsScreen({super.key, this.profile});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _apps = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final uid = _supabase.auth.currentUser!.id;
      final data = await _supabase
          .from('applications')
          .select()
          .eq('worker_id', uid)
          .order('created_at', ascending: false);
      if (mounted) setState(() { _apps = List<Map<String, dynamic>>.from(data); _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _withdraw(String appId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('withdraw_confirm_title'.tr(),
            style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: Text('withdraw_confirm_body'.tr(),
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: Text('cancel'.tr(),
                  style: const TextStyle(fontFamily: 'Poppins', color: AppColors.subtitleText))),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: Text('withdraw'.tr(),
                  style: const TextStyle(fontFamily: 'Poppins',
                      color: AppColors.errorRed, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (ok == true) {
      await _supabase.from('applications').delete().eq('id', appId);
      _load();
    }
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'accepted':  return AppColors.successGreen;
      case 'rejected':  return AppColors.errorRed;
      case 'interview': return AppColors.accentOrange;
      default:          return AppColors.primaryBlue;
    }
  }

  Color _statusBg(String? status) {
    switch (status) {
      case 'accepted':  return AppColors.successGreenPale;
      case 'rejected':  return AppColors.errorRedPale;
      case 'interview': return AppColors.accentOrangePale;
      default:          return AppColors.primaryBluePale;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: _buildAppBar('applications'.tr()),
      body: _loading
          ? const Center(child: DotLoader(color: AppColors.primaryBlue))
          : _apps.isEmpty
              ? _EmptyState(
                  icon: Icons.description_outlined,
                  message: 'no_applications'.tr(),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _apps.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final app    = _apps[i];
                    final status = app['status'] as String?;
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Text(
                                app['job_title'] ?? '—',
                                style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.headingText),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _statusBg(status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status != null ? _tryTr('status_$status') : '—',
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _statusColor(status)),
                              ),
                            ),
                          ]),
                          const SizedBox(height: 4),
                          Text(app['company_name'] ?? '—',
                              style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: AppColors.subtitleText)),
                          if (app['location'] != null) ...[
                            const SizedBox(height: 2),
                            Row(children: [
                              const Icon(Icons.location_on_outlined,
                                  size: 13, color: AppColors.subtitleText),
                              const SizedBox(width: 3),
                              Text(app['location'],
                                  style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 12,
                                      color: AppColors.subtitleText)),
                            ]),
                          ],
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _withdraw(app['id'].toString()),
                              icon: const Icon(Icons.close_rounded,
                                  size: 16, color: AppColors.errorRed),
                              label: Text('withdraw'.tr(),
                                  style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      color: AppColors.errorRed,
                                      fontWeight: FontWeight.w600)),
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.errorRedPale,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SAVED JOBS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class SavedJobsScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const SavedJobsScreen({super.key, this.profile});

  @override
  State<SavedJobsScreen> createState() => _SavedJobsScreenState();
}

class _SavedJobsScreenState extends State<SavedJobsScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _jobs = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final uid = _supabase.auth.currentUser!.id;
      final data = await _supabase
          .from('saved_jobs')
          .select('*, jobs(*)')
          .eq('worker_id', uid)
          .order('created_at', ascending: false);
      if (mounted) setState(() { _jobs = List<Map<String, dynamic>>.from(data); _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _unsave(String savedId) async {
    await _supabase.from('saved_jobs').delete().eq('id', savedId);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: _buildAppBar('saved_jobs'.tr()),
      body: _loading
          ? const Center(child: DotLoader(color: AppColors.primaryBlue))
          : _jobs.isEmpty
              ? _EmptyState(
                  icon: Icons.bookmark_border_rounded,
                  message: 'no_saved_jobs'.tr(),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _jobs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final saved = _jobs[i];
                    final job   = saved['jobs'] as Map<String, dynamic>? ?? {};
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.primaryBluePale,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.work_outline_rounded,
                                color: AppColors.primaryBlue, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(job['title'] ?? '—',
                                  style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.headingText)),
                              const SizedBox(height: 3),
                              Text(job['company_name'] ?? '—',
                                  style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      color: AppColors.subtitleText)),
                              if (job['location'] != null) ...[
                                const SizedBox(height: 3),
                                Row(children: [
                                  const Icon(Icons.location_on_outlined,
                                      size: 13, color: AppColors.subtitleText),
                                  const SizedBox(width: 3),
                                  Text(job['location'],
                                      style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 12,
                                          color: AppColors.subtitleText)),
                                ]),
                              ],
                            ],
                          )),
                          IconButton(
                            onPressed: () =>
                                _unsave(saved['id'].toString()),
                            icon: const Icon(Icons.bookmark_remove_outlined,
                                color: AppColors.errorRed, size: 22),
                            tooltip: 'unsave'.tr(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  POSTED JOBS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class PostedJobsScreen extends StatefulWidget {
  final Map<String, dynamic>? profile;
  const PostedJobsScreen({super.key, this.profile});

  @override
  State<PostedJobsScreen> createState() => _PostedJobsScreenState();
}

class _PostedJobsScreenState extends State<PostedJobsScreen> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _jobs = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final uid = _supabase.auth.currentUser!.id;
      final data = await _supabase
          .from('jobs')
          .select()
          .eq('posted_by', uid)
          .order('created_at', ascending: false);
      if (mounted) setState(() { _jobs = List<Map<String, dynamic>>.from(data); _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _delete(String jobId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('delete_job_title'.tr(),
            style: const TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w700)),
        content: Text('delete_job_body'.tr(),
            style: const TextStyle(fontFamily: 'Poppins', fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: Text('cancel'.tr(),
                  style: const TextStyle(fontFamily: 'Poppins', color: AppColors.subtitleText))),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: Text('delete'.tr(),
                  style: const TextStyle(fontFamily: 'Poppins',
                      color: AppColors.errorRed, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (ok == true) {
      await _supabase.from('jobs').delete().eq('id', jobId);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: _buildAppBar('posted_jobs'.tr()),
      body: _loading
          ? const Center(child: DotLoader(color: AppColors.primaryBlue))
          : _jobs.isEmpty
              ? _EmptyState(
                  icon: Icons.work_outline_rounded,
                  message: 'no_posted_jobs'.tr(),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _jobs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final job = _jobs[i];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Text(job['title'] ?? '—',
                                  style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.headingText)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: job['is_active'] == true
                                    ? AppColors.successGreenPale
                                    : AppColors.warningYellowPale,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                job['is_active'] == true
                                    ? 'status_active'.tr()
                                    : 'status_paused'.tr(),
                                style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: job['is_active'] == true
                                        ? AppColors.successGreen
                                        : AppColors.warningYellow),
                              ),
                            ),
                          ]),
                          const SizedBox(height: 4),
                          Text(
                            '${job['application_count'] ?? 0} ${'applicants'.tr()}',
                            style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: AppColors.subtitleText),
                          ),
                          const SizedBox(height: 12),
                          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                            TextButton.icon(
                              onPressed: () async {
                                await _supabase.from('jobs').update({
                                  'is_active': !(job['is_active'] == true),
                                }).eq('id', job['id'].toString());
                                _load();
                              },
                              icon: Icon(
                                job['is_active'] == true
                                    ? Icons.pause_circle_outline_rounded
                                    : Icons.play_circle_outline_rounded,
                                size: 16,
                                color: AppColors.primaryBlue,
                              ),
                              label: Text(
                                job['is_active'] == true
                                    ? 'pause'.tr()
                                    : 'resume'.tr(),
                                style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 13,
                                    color: AppColors.primaryBlue,
                                    fontWeight: FontWeight.w600),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.primaryBluePale,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton.icon(
                              onPressed: () => _delete(job['id'].toString()),
                              icon: const Icon(Icons.delete_outline_rounded,
                                  size: 16, color: AppColors.errorRed),
                              label: Text('delete'.tr(),
                                  style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 13,
                                      color: AppColors.errorRed,
                                      fontWeight: FontWeight.w600)),
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.errorRedPale,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                              ),
                            ),
                          ]),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SETTINGS SCREEN
// ─────────────────────────────────────────────────────────────────────────────

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _jobAlerts       = true;
  bool _appUpdates      = true;
  bool _messages        = false;
  bool _profileVisible  = true;
  bool _showContact     = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgTop,
      appBar: _buildAppBar('settings'.tr()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            title: 'notifications'.tr(),
            children: [
              _ToggleTile(
                icon: Icons.notifications_outlined,
                label: 'job_alerts'.tr(),
                value: _jobAlerts,
                onChanged: (v) => setState(() => _jobAlerts = v),
              ),
              _ToggleTile(
                icon: Icons.assignment_outlined,
                label: 'application_updates'.tr(),
                value: _appUpdates,
                onChanged: (v) => setState(() => _appUpdates = v),
              ),
              _ToggleTile(
                icon: Icons.chat_bubble_outline_rounded,
                label: 'messages'.tr(),
                value: _messages,
                onChanged: (v) => setState(() => _messages = v),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'privacy'.tr(),
            children: [
              _ToggleTile(
                icon: Icons.visibility_outlined,
                label: 'profile_visible'.tr(),
                value: _profileVisible,
                onChanged: (v) => setState(() => _profileVisible = v),
              ),
              _ToggleTile(
                icon: Icons.phone_outlined,
                label: 'show_contact'.tr(),
                value: _showContact,
                onChanged: (v) => setState(() => _showContact = v),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'language'.tr(),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Locale>(
                    isExpanded: true,
                    value: context.locale,
                    style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 14,
                        color: AppColors.bodyText),
                    items: const [
                      DropdownMenuItem(
                          value: Locale('en'), child: Text('English')),
                      DropdownMenuItem(
                          value: Locale('hi'), child: Text('हिंदी')),
                      DropdownMenuItem(
                          value: Locale('mr'), child: Text('मराठी')),
                    ],
                    onChanged: (locale) {
                      if (locale != null) context.setLocale(locale);
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SectionCard(
            title: 'danger_zone'.tr(),
            children: [
              GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    title: Text('delete_account_title'.tr(),
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: AppColors.headingText)),
                    content: Text('delete_account_body'.tr(),
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: AppColors.bodyText)),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text('cancel'.tr(),
                              style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  color: AppColors.subtitleText))),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text('delete'.tr(),
                              style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  color: AppColors.errorRed,
                                  fontWeight: FontWeight.w700))),
                    ],
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.errorRedPale,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.errorRedLight),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.delete_forever_outlined,
                        color: AppColors.errorRed, size: 20),
                    const SizedBox(width: 10),
                    Text('delete_account'.tr(),
                        style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.errorRed)),
                  ]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════════════

// ── Arc clipper ──────────────────────────────────────────────────────────────
class _ArcClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
        size.width / 2, size.height + 30, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(_) => false;
}

// ── Icon button (for arc) ────────────────────────────────────────────────────
class _IconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.25),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

// ── Stats row ────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final String views, apps, saved;
  final VoidCallback? onAppsTap, onSavedTap;
  const _StatsRow({
    required this.views,
    required this.apps,
    required this.saved,
    this.onAppsTap,
    this.onSavedTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3))],
      ),
      child: Row(children: [
        _StatCell(value: views,  label: 'profile_views_label'.tr()),
        _vDivider(),
        GestureDetector(
          onTap: onAppsTap,
          child: _StatCell(value: apps, label: 'applications_label'.tr()),
        ),
        _vDivider(),
        GestureDetector(
          onTap: onSavedTap,
          child: _StatCell(value: saved, label: 'saved_label'.tr()),
        ),
      ]),
    );
  }

  Widget _vDivider() =>
      Container(width: 1, height: 36, color: AppColors.divider);
}

class _StatCell extends StatelessWidget {
  final String value, label;
  const _StatCell({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.headingText)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.subtitleText)),
        ]),
      ),
    );
  }
}

// ── Menu section ─────────────────────────────────────────────────────────────
class _MenuSection extends StatelessWidget {
  final String title;
  final List<_MenuItem> items;
  const _MenuSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.headingText)),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardWhite,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: [BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2))],
          ),
          child: Column(
            children: items.asMap().entries.map((e) {
              final isLast = e.key == items.length - 1;
              return Column(children: [
                _MenuTile(item: e.value),
                if (!isLast)
                  const Divider(
                      height: 1, color: AppColors.divider,
                      indent: 50, endIndent: 16),
              ]);
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String badge;
  final VoidCallback onTap;
  const _MenuItem({
    required this.icon,
    required this.label,
    required this.badge,
    required this.onTap,
  });
}

class _MenuTile extends StatelessWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              color: AppColors.primaryBluePale,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(item.icon, size: 18, color: AppColors.primaryBlue),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(item.label,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.bodyText)),
          ),
          if (item.badge.isNotEmpty && item.badge != '0')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primaryBluePale,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(item.badge,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue)),
            ),
          const SizedBox(width: 8),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: AppColors.subtitleText),
        ]),
      ),
    );
  }
}

// ── Section card ─────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryBlue)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

// ── Info tile (read-only row) ─────────────────────────────────────────────────
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoTile(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 18, color: AppColors.primaryBlue),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.subtitleText)),
            Text(value,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.bodyText)),
          ],
        )),
      ]),
    );
  }
}

// ── Text field ───────────────────────────────────────────────────────────────
class _BuildField extends StatelessWidget {
  final TextEditingController? controller;
  final String label, hint;
  final IconData icon;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int? maxLength;
  final String? Function(String?)? validator;

  const _BuildField({
    this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      maxLength: maxLength,
      validator: validator,
      style: const TextStyle(
          fontFamily: 'Poppins', fontSize: 14, color: AppColors.bodyText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.subtitleText),
        hintText: hint,
        hintStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            color: AppColors.hintText),
        prefixIcon: Icon(icon, size: 20, color: AppColors.subtitleText),
        filled: true,
        fillColor: AppColors.cardWhite,
        contentPadding:
            const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppColors.primaryBlue, width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.errorRed)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppColors.errorRed, width: 1.5)),
        errorStyle: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11.5,
            color: AppColors.errorRed),
      ),
    );
  }
}

// ── Dropdown ─────────────────────────────────────────────────────────────────
class _DropdownField extends StatelessWidget {
  final String? value;
  final String hint;
  final IconData icon;
  final List<String> keys;
  final ValueChanged<String?> onChanged;
  const _DropdownField({
    required this.value,
    required this.hint,
    required this.icon,
    required this.keys,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.subtitleText),
          hint: Row(children: [
            Icon(icon, size: 18, color: AppColors.subtitleText),
            const SizedBox(width: 10),
            Text(hint,
                style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    color: AppColors.hintText)),
          ]),
          items: keys.map((k) {
            String label;
            try { label = k.tr(); } catch (_) { label = k; }
            return DropdownMenuItem(
              value: k,
              child: Text(label,
                  style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: AppColors.bodyText)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ── Primary button ────────────────────────────────────────────────────────────
class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PrimaryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: AppColors.gradientButton(),
        child: Center(
          child: Text(label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white)),
        ),
      ),
    );
  }
}

// ── Toggle tile ───────────────────────────────────────────────────────────────
class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(children: [
        Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
            color: AppColors.primaryBluePale,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 18, color: AppColors.primaryBlue),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.bodyText)),
        ),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.primaryBlue,
        ),
      ]),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(
              color: AppColors.primaryBluePale,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 34, color: AppColors.primaryBlueLight),
          ),
          const SizedBox(height: 16),
          Text(message,
              style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtitleText)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  HELPERS
// ═══════════════════════════════════════════════════════════════════════════

// Safe translate — returns key itself if translation missing
String _tryTr(String key) {
  try { return key.tr(); } catch (_) { return key; }
}

// Consistent AppBar across all sub-screens
PreferredSizeWidget _buildAppBar(String title) {
  return AppBar(
    backgroundColor: AppColors.bgTop,
    elevation: 0,
    centerTitle: true,
    iconTheme: const IconThemeData(color: AppColors.headingText),
    title: Text(
      title,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.headingText,
      ),
    ),
    systemOverlayStyle: const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
}

// Smooth right-to-left slide route
Route<T> _slide<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder: (_, anim, __, child) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
      child: child,
    ),
    transitionDuration: const Duration(milliseconds: 280),
  );
}