
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/strikr_theme.dart';
import '../../widgets/fitness_ui.dart';
import 'profile_repository.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.onSignOut, this.userId});

  final VoidCallback? onSignOut;
  /// Pass another Firebase UID to show that member's public profile.
  final String? userId;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileRepository _repository = ProfileRepository();

  @override
  void initState() {
    super.initState();
    if (_repository.currentUser != null) {
      _repository.ensureOwnerProfile().catchError((Object error) {
        debugPrint('Could not initialize Zenixx profile: $error');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _repository.currentUser;
    final userId = widget.userId ?? currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Sign in to view a profile.')),
      );
    }
    final isOwner = currentUser?.uid == userId;

    return Scaffold(
      appBar: AppBar(title: Text(isOwner ? 'Profile' : 'Member profile')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _repository.watchProfile(userId),
        builder: (context, profileSnapshot) {
          if (profileSnapshot.hasError) {
            return _ProfileMessage(
              message: 'Could not load this profile. Check your connection and Firebase rules.',
            );
          }
          if (profileSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = profileSnapshot.data?.data() ?? <String, dynamic>{};
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _repository.watchWeightLogs(userId),
            builder: (context, weightSnapshot) {
              if (weightSnapshot.hasError) {
                return _ProfileMessage(message: 'Could not load weight history. Check Firestore rules.');
              }
              if (weightSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _repository.watchWorkoutLogs(userId),
                builder: (context, workoutSnapshot) {
                  if (workoutSnapshot.hasError) {
                    return _ProfileMessage(message: 'Could not load workout history. Check Firestore rules.');
                  }
                  if (workoutSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final weights = weightSnapshot.data?.docs ?? const [];
                  final workouts = workoutSnapshot.data?.docs ?? const [];
                  if (!isOwner) {
                    return _profileBody(
                      userId: userId,
                      isOwner: false,
                      profile: profile,
                      weights: weights,
                      workouts: workouts,
                      currentUser: currentUser,
                      joinedAt: null,
                    );
                  }
                  return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                    stream: _repository.watchAccount(userId),
                    builder: (context, accountSnapshot) {
                      final storedJoinDate = accountSnapshot.data?.data()?['joinedAt'];
                      final joinedAt = storedJoinDate is Timestamp
                          ? storedJoinDate.toDate()
                          : currentUser?.metadata.creationTime;
                      return _profileBody(
                        userId: userId,
                        isOwner: true,
                        profile: profile,
                        weights: weights,
                        workouts: workouts,
                        currentUser: currentUser,
                        joinedAt: joinedAt,
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _profileBody({
    required String userId,
    required bool isOwner,
    required Map<String, dynamic> profile,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> weights,
    required List<QueryDocumentSnapshot<Map<String, dynamic>>> workouts,
    required User? currentUser,
    required DateTime? joinedAt,
  }) {
    final displayName = (profile['displayName'] as String?)?.trim();
    final name = displayName == null || displayName.isEmpty ? 'Zenixx member' : displayName;
    final streak = _currentStreak(workouts);
    final badge = _badgeFor(streak);
    final calories = workouts.fold<int>(
      0,
      (sum, doc) => sum + ((doc.data()['caloriesBurned'] as num?)?.round() ?? 0),
    );
    final minutes = workouts.fold<int>(
      0,
      (sum, doc) => sum + ((doc.data()['durationMinutes'] as num?)?.round() ?? 0),
    );
    final orderedWeights = [...weights]
      ..sort((a, b) => _dateOf(a.data()['loggedAt']).compareTo(_dateOf(b.data()['loggedAt'])));
    final currentWeight = (profile['currentWeightKg'] as num?)?.toDouble() ??
        (orderedWeights.isEmpty ? null : (orderedWeights.last.data()['weightKg'] as num?)?.toDouble());
    final initialWeight = orderedWeights.isEmpty
        ? null
        : (orderedWeights.first.data()['weightKg'] as num?)?.toDouble();
    final lost = initialWeight == null || currentWeight == null
        ? null
        : (initialWeight - currentWeight).clamp(0, double.infinity).toDouble();
    final photoPath = profile['photoPath'] as String?;

    return FitnessScreenBackground(
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 36),
              children: [
                _identityCard(
                  name: name,
                  email: isOwner ? currentUser?.email : null,
                  photoPath: photoPath,
                  badge: badge.title,
                  isOwner: isOwner,
                  joinedAt: joinedAt,
                  onEdit: () => _openEditProfile({...profile, 'joinedAt': joinedAt}),
                ),
                const SizedBox(height: 14),
                _infoCard(profile: profile, currentWeight: currentWeight, isOwner: isOwner, joinedAt: joinedAt,
                    onEdit: isOwner ? () => _openEditProfile({...profile, 'joinedAt': joinedAt}) : null),
                const SizedBox(height: 14),
                _sectionHeader('TRAINING STATS', Icons.insights_rounded),
                const SizedBox(height: 10),
                _statsGrid(
                  calories: calories,
                  minutes: minutes,
                  weightLost: lost,
                  streak: streak,
                ),
                const SizedBox(height: 20),
                _badgeCard(badge: badge, streak: streak),
                const SizedBox(height: 20),
                _chartCard(
                  title: 'Weight history',
                  subtitle: 'Your saved weight entries',
                  child: _WeightLineChart(
                    values: orderedWeights
                        .map((doc) => (doc.data()['weightKg'] as num?)?.toDouble())
                        .whereType<double>()
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
                _chartCard(
                  title: 'Calories burned',
                  subtitle: 'Daily total for the last 7 days',
                  child: _CaloriesBarChart(workouts: workouts),
                ),
                if (isOwner) ...[
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _showWorkoutLogForm,
                    icon: const Icon(Icons.add_chart_rounded),
                    label: const Text('Add workout log'),
                  ),
                  const SizedBox(height: 20),
                  _settingsSection(userId),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _identityCard({
    required String name,
    required String? email,
    required String? photoPath,
    required String badge,
    required bool isOwner,
    required DateTime? joinedAt,
    required VoidCallback onEdit,
  }) => FitnessCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Stack(
              children: [
                _ProfileAvatar(photoPath: photoPath, radius: 50),
                if (isOwner)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Material(
                      color: StrikrColors.accent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onEdit,
                        child: const Padding(
                          padding: EdgeInsets.all(9),
                          child: Icon(Icons.edit_rounded, size: 17, color: StrikrColors.backgroundDeep),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 13),
            Text(name, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: StrikrColors.textPrimary)),
            if (email != null && email.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(email, textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: StrikrColors.textSecondary)),
            ],
            if (joinedAt != null) ...[
              const SizedBox(height: 3),
              Text('Member since ${_formatDate(joinedAt)}',
                  style: const TextStyle(fontSize: 12, color: StrikrColors.textSecondary)),
            ],
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: StrikrColors.accent.withValues(alpha: 0.12),
                border: Border.all(color: StrikrColors.accent.withValues(alpha: 0.32)),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.workspace_premium_rounded, size: 17, color: StrikrColors.accent),
                  const SizedBox(width: 6),
                  Text(badge.toUpperCase(), style: const TextStyle(fontSize: 11, letterSpacing: 1, fontWeight: FontWeight.w800, color: StrikrColors.accent)),
                ]),
              ),
            ),
          ],
        ),
      );

  Widget _infoCard({
    required Map<String, dynamic> profile,
    required double? currentWeight,
    required bool isOwner,
    required DateTime? joinedAt,
    required VoidCallback? onEdit,
  }) => FitnessCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(children: [
              const Expanded(child: Text('ABOUT', style: TextStyle(fontSize: 12, letterSpacing: 1.2, fontWeight: FontWeight.w800))),
              if (isOwner)
                IconButton(
                  tooltip: 'Edit profile',
                  visualDensity: VisualDensity.compact,
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, color: StrikrColors.accent, size: 19),
                ),
            ]),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    icon: Icons.cake_outlined,
                    label: 'Age',
                    value: _value(profile['age'], suffix: ' years'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _InfoTile(
                    icon: Icons.wc_outlined,
                    label: 'Gender',
                    value: _text(profile['gender']),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    icon: Icons.height_rounded,
                    label: 'Height',
                    value: _value(profile['heightCm'], suffix: ' cm'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _InfoTile(
                    icon: Icons.monitor_weight_outlined,
                    label: 'Weight',
                    value: _value(currentWeight, suffix: ' kg'),
                  ),
                ),
              ],
            ),
            if (isOwner && joinedAt != null) ...[
              const SizedBox(height: 8),
              _InfoTile(
                icon: Icons.event_outlined,
                label: 'Join date',
                value: _formatDate(joinedAt),
              ),
            ],
          ],
        ),
      );

  Widget _sectionHeader(String title, IconData icon) => Row(children: [
        Icon(icon, size: 18, color: StrikrColors.accent),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 12, letterSpacing: 1.2, fontWeight: FontWeight.w800, color: StrikrColors.textPrimary)),
      ]);

  Widget _statsGrid({required int calories, required int minutes, required double? weightLost, required int streak}) {
    final availableWidth = (MediaQuery.sizeOf(context).width - 36).clamp(0.0, 760.0).toDouble();
    final cardWidth = (availableWidth - 10) / 2;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _StatTile(width: cardWidth, icon: Icons.local_fire_department_rounded, title: 'Calories burned', value: '$calories', unit: 'kcal'),
        _StatTile(width: cardWidth, icon: Icons.timer_outlined, title: 'Training time', value: _duration(minutes), unit: 'total'),
        _StatTile(width: cardWidth, icon: Icons.monitor_weight_outlined, title: 'Weight lost', value: weightLost == null ? '—' : weightLost.toStringAsFixed(1), unit: 'kg'),
        _StatTile(width: cardWidth, icon: Icons.bolt_rounded, title: 'Current streak', value: '$streak', unit: streak == 1 ? 'day' : 'days'),
      ],
    );
  }

  Widget _badgeCard({required _BadgeInfo badge, required int streak}) => FitnessCard(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.military_tech_rounded, color: StrikrColors.accent),
            const SizedBox(width: 9),
            const Expanded(child: Text('STREAK BADGE', style: TextStyle(fontSize: 12, letterSpacing: 1.2, fontWeight: FontWeight.w800))),
            Text('$streak days', style: const TextStyle(color: StrikrColors.textSecondary, fontSize: 12)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Text(badge.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: StrikrColors.accent)),
            const Spacer(),
            if (badge.nextTitle != null) Text('Next: ${badge.nextTitle}', style: const TextStyle(fontSize: 12, color: StrikrColors.textSecondary)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 9,
              value: badge.progress,
              backgroundColor: StrikrColors.border,
              color: StrikrColors.accent,
            ),
          ),
          const SizedBox(height: 7),
          Text(badge.nextTitle == null ? 'Top level reached' : '${badge.daysToNext} more day${badge.daysToNext == 1 ? '' : 's'} to ${badge.nextTitle}',
              style: const TextStyle(fontSize: 12, color: StrikrColors.textSecondary)),
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: _badgeLevels.map((level) => _BadgePill(title: level.title, selected: level.title == badge.title)).toList()),
        ]),
      );

  Widget _chartCard({required String title, required String subtitle, required Widget child}) => FitnessCard(
        padding: const EdgeInsets.fromLTRB(17, 16, 17, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: StrikrColors.textSecondary)),
          const SizedBox(height: 12),
          child,
        ]),
      );

  Widget _settingsSection(String userId) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionHeader('ACCOUNT SETTINGS', Icons.tune_rounded),
        const SizedBox(height: 9),
        FitnessCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(children: [
            _SettingsTile(icon: Icons.edit_note_rounded, title: 'Edit Profile', onTap: () async {
              final profile = (await _repository.profileRef(userId).get()).data() ?? <String, dynamic>{};
              final joinedAt = await _repository.loadJoinDate(userId);
              if (mounted) _openEditProfile({...profile, 'joinedAt': joinedAt});
            }),
            const Divider(height: 1, indent: 16, endIndent: 16),
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _repository.watchSettings(userId),
              builder: (context, snapshot) {
                final enabled = snapshot.data?.data()?['notificationsEnabled'] as bool? ?? true;
                return SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined, color: StrikrColors.accent),
                  title: const Text('Notifications'),
                  subtitle: const Text('Preference saved to your account'),
                  value: enabled,
                  activeTrackColor: StrikrColors.accent,
                  onChanged: (value) => _repository.setNotificationsEnabled(value).catchError((Object error) => _showMessage('Could not save preference: $error')),
                );
              },
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _SettingsTile(icon: Icons.lock_outline_rounded, title: 'Privacy & Security', onTap: _openPrivacy),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _SettingsTile(icon: Icons.help_outline_rounded, title: 'Help & Support', onTap: _openHelp),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _SettingsTile(icon: Icons.delete_outline_rounded, title: 'Delete Account', danger: true, onTap: _confirmDeleteAccount),
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _confirmLogout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log out'),
            style: OutlinedButton.styleFrom(foregroundColor: StrikrColors.danger, side: const BorderSide(color: StrikrColors.danger)),
          ),
        ),
      ]);

  void _openEditProfile(Map<String, dynamic> profile) {
    Navigator.of(context).push<void>(MaterialPageRoute<void>(
      builder: (_) => EditProfilePage(repository: _repository, profile: profile),
    ));
  }

  void _openPrivacy() => Navigator.of(context).push<void>(MaterialPageRoute<void>(
        builder: (_) => const _InformationPage(
          title: 'Privacy & Security',
          icon: Icons.lock_outline_rounded,
          paragraphs: [
            'Your email address, account join date, and settings are private to your account.',
            'Signed-in Zenixx members can see your name, profile photo, badge, age, gender, height, current weight, workout totals, and public charts.',
            'Only you can edit your profile, weight history, workout logs, and account settings.',
          ],
        ),
      ));

  void _openHelp() => Navigator.of(context).push<void>(MaterialPageRoute<void>(
        builder: (_) => const _InformationPage(
          title: 'Help & Support',
          icon: Icons.support_agent_rounded,
          paragraphs: [
            'Use Edit Profile to update your personal details and profile photo. Saving a new weight adds an entry to your weight history.',
            'Use Add workout log to record training minutes and calories. Your totals and charts update from Firestore.',
            'For account access or safety concerns, contact the Zenixx app administrator.',
          ],
        ),
      ));

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can sign back in at any time.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Log out')),
        ],
      ),
    );
    if (shouldLogout != true) return;
    if (widget.onSignOut != null) {
      widget.onSignOut!();
    } else {
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final email = _repository.currentUser?.email;
    if (email == null || email.isEmpty) {
      _showMessage('Account deletion is available for email/password accounts.');
      return;
    }
    final passwordController = TextEditingController();
    final password = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete account permanently?'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('This removes your profile, logs, and profile photo. Existing chat messages remain. This cannot be undone.'),
          const SizedBox(height: 14),
          TextField(controller: passwordController, obscureText: true, decoration: InputDecoration(labelText: 'Password for $email')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, passwordController.text), child: const Text('Delete account')),
        ],
      ),
    );
    passwordController.dispose();
    if (password == null || password.isEmpty) return;
    try {
      await _repository.deleteAccount(password);
      widget.onSignOut?.call();
    } on FirebaseAuthException catch (error) {
      _showMessage(error.code == 'wrong-password' || error.code == 'invalid-credential'
          ? 'The password was not accepted.'
          : 'Could not delete the account: ${error.message ?? error.code}');
    } catch (error) {
      _showMessage('Could not delete the account: $error');
    }
  }

  Future<void> _showWorkoutLogForm() async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final minutes = TextEditingController();
    final calories = TextEditingController();
    final save = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add workout log'),
        content: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: name, maxLength: 60, decoration: const InputDecoration(labelText: 'Workout name'), validator: (v) => v == null || v.trim().isEmpty ? 'Enter a workout name.' : null),
            TextFormField(controller: minutes, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Training minutes'), validator: (v) => _positiveIntError(v, 1440)),
            TextFormField(controller: calories, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Calories burned'), validator: (v) => _nonNegativeIntError(v, 5000)),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () { if (formKey.currentState!.validate()) Navigator.pop(dialogContext, true); }, child: const Text('Save log')),
        ],
      ),
    );
    if (save == true) {
      try {
        await _repository.addWorkoutLog(
          workoutName: name.text,
          durationMinutes: int.parse(minutes.text),
          caloriesBurned: int.parse(calories.text),
        );
        _showMessage('Workout saved. Your stats are updating.');
      } catch (error) {
        _showMessage('Could not save workout: $error');
      }
    }
    name.dispose();
    minutes.dispose();
    calories.dispose();
  }

  void _showMessage(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  int _currentStreak(List<QueryDocumentSnapshot<Map<String, dynamic>>> workouts) {
    final dates = workouts
        .map((doc) => _dateOf(doc.data()['loggedAt']))
        .where((date) => date.millisecondsSinceEpoch > 0)
        .map((date) => DateTime(date.year, date.month, date.day))
        .toSet();
    if (dates.isEmpty) return 0;
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final latest = dates.reduce((a, b) => a.isAfter(b) ? a : b);
    final inactiveDays = todayOnly.difference(latest).inDays;
    if (inactiveDays < 0 || inactiveDays >= 7) return 0;
    var count = 0;
    var cursor = latest;
    while (dates.contains(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({required this.repository, required this.profile, super.key});
  final ProfileRepository repository;
  final Map<String, dynamic> profile;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  String? _gender;
  String _nutritionGoal = 'maintain';
  bool _loadingNutritionGoal = true;
  DateTime? _joinedAt;
  String? _photoPath;
  XFile? _newPhoto;
  bool _saving = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final data = widget.profile;
    _name = TextEditingController(text: data['displayName'] as String? ?? widget.repository.currentUser?.displayName ?? '');
    _age = TextEditingController(text: data['age']?.toString() ?? '');
    _height = TextEditingController(text: data['heightCm']?.toString() ?? '');
    _weight = TextEditingController(text: data['currentWeightKg']?.toString() ?? '');
    _gender = data['gender'] as String?;
    final savedJoinDate = data['joinedAt'];
    _joinedAt = savedJoinDate is Timestamp
        ? savedJoinDate.toDate()
        : savedJoinDate is DateTime
            ? savedJoinDate
            : widget.repository.currentUser?.metadata.creationTime;
    _photoPath = data['photoPath'] as String?;
    _loadNutritionGoal();
  }

  Future<void> _loadNutritionGoal() async {
    try {
      final goal = await widget.repository.loadNutritionGoal();
      if (!mounted) return;
      setState(() {
        _nutritionGoal = goal;
        _loadingNutritionGoal = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingNutritionGoal = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Edit profile')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: Column(children: [
                      if (_newPhoto != null)
                        FutureBuilder<Uint8List>(future: _newPhoto!.readAsBytes(), builder: (context, snapshot) => CircleAvatar(radius: 52, backgroundImage: snapshot.hasData ? MemoryImage(snapshot.data!) : null, child: snapshot.hasData ? null : const Icon(Icons.person, size: 48)))
                      else
                        _ProfileAvatar(photoPath: _photoPath, radius: 52),
                      const SizedBox(height: 9),
                      TextButton.icon(onPressed: _saving ? null : _pickPhoto, icon: const Icon(Icons.photo_camera_outlined), label: const Text('Change profile photo')),
                      const Text('JPG, PNG, or another image · max 5 MB', style: TextStyle(fontSize: 11, color: StrikrColors.textSecondary)),
                    ]),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(controller: _name, maxLength: 60, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person_outline_rounded)), validator: (value) => value == null || value.trim().isEmpty ? 'Enter your name.' : null),
                  const SizedBox(height: 12),
                  TextFormField(initialValue: widget.repository.currentUser?.email ?? '', readOnly: true, decoration: const InputDecoration(labelText: 'Email (managed by sign-in)', prefixIcon: Icon(Icons.email_outlined))),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _gender,
                    decoration: const InputDecoration(labelText: 'Gender', prefixIcon: Icon(Icons.wc_outlined)),
                    items: const [
                      DropdownMenuItem(value: 'Woman', child: Text('Woman')),
                      DropdownMenuItem(value: 'Man', child: Text('Man')),
                      DropdownMenuItem(value: 'Non-binary', child: Text('Non-binary')),
                      DropdownMenuItem(value: 'Prefer not to say', child: Text('Prefer not to say')),
                    ],
                    onChanged: (value) => setState(() => _gender = value),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(controller: _age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Age', suffixText: 'years'), validator: (value) => _rangeIntError(value, 13, 120)),
                  const SizedBox(height: 12),
                  TextFormField(controller: _height, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Height', suffixText: 'cm'), validator: (value) => _rangeDoubleError(value, 80, 250)),
                  const SizedBox(height: 12),
                  TextFormField(controller: _weight, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Current weight', suffixText: 'kg'), validator: (value) => _rangeDoubleError(value, 20, 350)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: const Key('profile-nutrition-goal-selector'),
                    initialValue: _nutritionGoal,
                    decoration: const InputDecoration(
                      labelText: 'Weight goal',
                      prefixIcon: Icon(Icons.track_changes_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'maintain',
                        child: Text('Maintain Weight · balanced meals'),
                      ),
                      DropdownMenuItem(
                        value: 'loss',
                        child: Text('Lose Weight · lower-calorie meals'),
                      ),
                      DropdownMenuItem(
                        value: 'gain',
                        child: Text('Gain Weight · higher-calorie meals'),
                      ),
                    ],
                    onChanged: _loadingNutritionGoal || _saving
                        ? null
                        : (value) {
                            if (value != null) {
                              setState(() => _nutritionGoal = value);
                            }
                          },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined, color: StrikrColors.accent),
                    title: const Text('Join date'),
                    subtitle: Text(_joinedAt == null ? 'Choose a date' : _formatDate(_joinedAt!)),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: _saving ? null : _selectJoinDate,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(onPressed: _saving || _loadingNutritionGoal ? null : _save, icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined), label: Text(_saving ? 'Saving…' : 'Save profile')),
                ],
              ),
            ),
          ),
        ),
      );

  Future<void> _pickPhoto() async {
    final image = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1400, maxHeight: 1400, imageQuality: 82);
    if (image != null && mounted) setState(() => _newPhoto = image);
  }

  Future<void> _selectJoinDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _joinedAt ?? now,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked != null && mounted) setState(() => _joinedAt = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final oldPath = _photoPath;
    String? uploadedPath;
    var profileSaved = false;
    try {
      if (_newPhoto != null) {
        uploadedPath = await widget.repository.uploadPhoto(_newPhoto!);
      }
      await widget.repository.updateProfile(
        displayName: _name.text,
        age: _age.text.trim().isEmpty ? null : int.parse(_age.text),
        gender: _gender,
        heightCm: _height.text.trim().isEmpty ? null : double.parse(_height.text),
        weightKg: _weight.text.trim().isEmpty ? null : double.parse(_weight.text),
        nutritionGoal: _nutritionGoal,
        photoPath: _newPhoto == null ? null : uploadedPath,
      );
      profileSaved = true;
      if (_joinedAt != null) await widget.repository.updateJoinDate(_joinedAt!);
      if (_newPhoto != null && oldPath != null && oldPath.isNotEmpty && oldPath != uploadedPath) {
        try { await widget.repository.deletePhoto(oldPath); } catch (_) { /* Keep the saved profile if cleanup fails. */ }
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (!profileSaved && _newPhoto != null && uploadedPath != null && uploadedPath != oldPath) {
        try { await widget.repository.deletePhoto(uploadedPath); } catch (_) { /* Cleanup is best effort. */ }
      }
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save profile: $error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.photoPath, required this.radius});
  final String? photoPath;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    if (path == null || path.isEmpty) return CircleAvatar(radius: radius, backgroundColor: StrikrColors.surfaceRaised, child: Icon(Icons.person_rounded, size: radius, color: StrikrColors.textSecondary));
    return FutureBuilder<Uint8List?>(
      future: FirebaseStorage.instance.ref(path).getData(5 * 1024 * 1024),
      builder: (context, snapshot) => CircleAvatar(
        radius: radius,
        backgroundColor: StrikrColors.surfaceRaised,
        backgroundImage: snapshot.data == null ? null : MemoryImage(snapshot.data!),
        child: snapshot.hasError || !snapshot.hasData ? Icon(Icons.person_rounded, size: radius, color: StrikrColors.textSecondary) : null,
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(color: StrikrColors.surfaceRaised, borderRadius: BorderRadius.circular(15), border: Border.all(color: StrikrColors.border)),
        child: Row(children: [
          Icon(icon, size: 18, color: StrikrColors.accent),
          const SizedBox(width: 8),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 10, color: StrikrColors.textSecondary)), const SizedBox(height: 2), Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))])),
        ]),
      );
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.width, required this.icon, required this.title, required this.value, required this.unit});
  final double width;
  final IconData icon;
  final String title;
  final String value;
  final String unit;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: FitnessCard(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(width: 37, height: 37, decoration: BoxDecoration(color: StrikrColors.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, size: 19, color: StrikrColors.accent)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: StrikrColors.textSecondary)), const SizedBox(height: 3), Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)), Text(unit, style: const TextStyle(fontSize: 10, color: StrikrColors.textSecondary))])),
          ]),
        ),
      );
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({required this.title, required this.selected});
  final String title;
  final bool selected;
  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: selected ? StrikrColors.accent.withValues(alpha: 0.13) : StrikrColors.surfaceRaised, borderRadius: BorderRadius.circular(20), border: Border.all(color: selected ? StrikrColors.accent : StrikrColors.border)),
        child: Padding(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), child: Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: selected ? StrikrColors.accent : StrikrColors.textSecondary))),
      );
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.icon, required this.title, required this.onTap, this.danger = false});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool danger;
  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: danger ? StrikrColors.danger : StrikrColors.accent),
        title: Text(title, style: TextStyle(color: danger ? StrikrColors.danger : StrikrColors.textPrimary, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right_rounded, color: StrikrColors.textSecondary),
        onTap: onTap,
      );
}

class _InformationPage extends StatelessWidget {
  const _InformationPage({required this.title, required this.icon, required this.paragraphs});
  final String title;
  final IconData icon;
  final List<String> paragraphs;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          FitnessCard(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 34, color: StrikrColors.accent),
            const SizedBox(height: 14),
            for (final paragraph in paragraphs) ...[
              Text(paragraph, style: const TextStyle(height: 1.55, color: StrikrColors.textPrimary)),
              const SizedBox(height: 14),
            ],
          ])),
        ]),
      );
}

class _WeightLineChart extends StatelessWidget {
  const _WeightLineChart({required this.values});
  final List<double> values;
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 165,
        width: double.infinity,
        child: values.isEmpty
            ? const Center(child: Text('Save your weight in Edit Profile to start the chart.', textAlign: TextAlign.center, style: TextStyle(color: StrikrColors.textSecondary, fontSize: 12)))
            : CustomPaint(painter: _LineChartPainter(values)),
      );
}

class _LineChartPainter extends CustomPainter {
  const _LineChartPainter(this.values);
  final List<double> values;
  @override
  void paint(Canvas canvas, Size size) {
    const inset = 12.0;
    final chart = Rect.fromLTWH(inset, inset, size.width - inset * 2, size.height - inset * 2);
    final grid = Paint()..color = StrikrColors.border..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = chart.top + chart.height * i / 3;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), grid);
    }
    final minValue = values.reduce((a, b) => a < b ? a : b);
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final span = (maxValue - minValue).abs() < 0.1 ? 1.0 : maxValue - minValue;
    final points = List<Offset>.generate(values.length, (index) {
      final x = values.length == 1 ? chart.center.dx : chart.left + chart.width * index / (values.length - 1);
      final y = chart.bottom - ((values[index] - minValue) / span) * chart.height;
      return Offset(x, y);
    });
    final line = Paint()..color = StrikrColors.accent..strokeWidth = 3..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) { path.lineTo(point.dx, point.dy); }
      canvas.drawPath(path, line);
    }
    final dot = Paint()..color = StrikrColors.accent;
    for (final point in points) { canvas.drawCircle(point, 4, dot); }
    final text = TextPainter(textDirection: TextDirection.ltr);
    text.text = TextSpan(text: '${values.last.toStringAsFixed(1)} kg', style: const TextStyle(color: StrikrColors.textPrimary, fontSize: 11, fontWeight: FontWeight.w700));
    text.layout();
    text.paint(canvas, Offset(chart.right - text.width, chart.top + 2));
  }
  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => !listEquals(values, oldDelegate.values);
}

class _CaloriesBarChart extends StatelessWidget {
  const _CaloriesBarChart({required this.workouts});
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> workouts;
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = List<DateTime>.generate(7, (index) => today.subtract(Duration(days: 6 - index)));
    final totals = List<int>.generate(7, (index) {
      final day = days[index];
      return workouts.where((doc) {
        final date = _dateOf(doc.data()['loggedAt']);
        return date.year == day.year && date.month == day.month && date.day == day.day;
      }).fold<int>(0, (sum, doc) => sum + ((doc.data()['caloriesBurned'] as num?)?.round() ?? 0));
    });
    final maximum = totals.fold<int>(1, (a, b) => a > b ? a : b);
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return SizedBox(
      height: 150,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(7, (index) => Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text(totals[index] == 0 ? '' : '${totals[index]}', style: const TextStyle(fontSize: 9, color: StrikrColors.textSecondary)),
            const SizedBox(height: 5),
            Container(height: totals[index] == 0 ? 4 : 12 + 76 * totals[index] / maximum, decoration: BoxDecoration(color: totals[index] == 0 ? StrikrColors.border : StrikrColors.accent, borderRadius: BorderRadius.circular(6))),
            const SizedBox(height: 7),
            Text(labels[days[index].weekday - 1], style: const TextStyle(fontSize: 10, color: StrikrColors.textSecondary)),
          ]),
        ))),
      ),
    );
  }
}

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: StrikrColors.textSecondary))));
}

class _BadgeInfo {
  const _BadgeInfo({required this.title, required this.threshold, required this.nextTitle, required this.nextThreshold});
  final String title;
  final int threshold;
  final String? nextTitle;
  final int? nextThreshold;
  int get daysToNext => nextThreshold == null ? 0 : (nextThreshold! - threshold);
  double get progress => nextThreshold == null ? 1 : ((threshold / nextThreshold!).clamp(0, 1)).toDouble();
}

const _badgeLevels = <_BadgeInfo>[
  _BadgeInfo(title: 'Beginner', threshold: 0, nextTitle: 'Consistent', nextThreshold: 3),
  _BadgeInfo(title: 'Consistent', threshold: 3, nextTitle: 'Dedicated', nextThreshold: 7),
  _BadgeInfo(title: 'Dedicated', threshold: 7, nextTitle: 'Champion', nextThreshold: 30),
  _BadgeInfo(title: 'Champion', threshold: 30, nextTitle: 'Legend', nextThreshold: 100),
  _BadgeInfo(title: 'Legend', threshold: 100, nextTitle: null, nextThreshold: null),
];

_BadgeInfo _badgeFor(int streak) {
  var index = 0;
  for (var i = 0; i < _badgeLevels.length; i++) {
    if (streak >= _badgeLevels[i].threshold) index = i;
  }
  final level = _badgeLevels[index];
  if (level.nextThreshold == null) return level;
  return _BadgeInfo(
    title: level.title,
    threshold: streak - level.threshold,
    nextTitle: level.nextTitle,
    nextThreshold: level.nextThreshold! - level.threshold,
  );
}

DateTime _dateOf(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.fromMillisecondsSinceEpoch(0);
}

String _formatDate(DateTime date) => '${date.month}/${date.day}/${date.year}';

String _value(Object? value, {String suffix = ''}) {
  if (value == null) return 'Not set';
  if (value is num) return '${value % 1 == 0 ? value.toInt() : value.toStringAsFixed(1)}$suffix';
  return '$value$suffix';
}

String _text(Object? value) => value is String && value.isNotEmpty ? value : 'Not set';

String _duration(int minutes) => minutes < 60 ? '$minutes min' : '${minutes ~/ 60}h ${minutes % 60}m';

String? _rangeIntError(String? value, int min, int max) {
  if (value == null || value.trim().isEmpty) return null;
  final parsed = int.tryParse(value.trim());
  if (parsed == null || parsed < min || parsed > max) return 'Enter a number from $min to $max.';
  return null;
}

String? _rangeDoubleError(String? value, double min, double max) {
  if (value == null || value.trim().isEmpty) return null;
  final parsed = double.tryParse(value.trim());
  if (parsed == null || parsed < min || parsed > max) return 'Enter a value from $min to $max.';
  return null;
}

String? _positiveIntError(String? value, int max) {
  final parsed = int.tryParse(value?.trim() ?? '');
  if (parsed == null || parsed < 1 || parsed > max) return 'Enter a number from 1 to $max.';
  return null;
}

String? _nonNegativeIntError(String? value, int max) {
  final parsed = int.tryParse(value?.trim() ?? '');
  if (parsed == null || parsed < 0 || parsed > max) return 'Enter a number from 0 to $max.';
  return null;
}
