// lib/screens/signup_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'success_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _dob = TextEditingController();

  bool _showPassword = false;
  bool _isLoading = false;

  // Avatar choices
  final List<String> _avatars = ['🧑‍🚀','🐯','🐳','🦄','🤖'];
  String? _selectedAvatar;

  // Mild bounce animation on valid field
  late final AnimationController _bounceCtrl =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
  late final Animation<double> _scale =
      Tween(begin: 1.0, end: 1.04).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeOut));

  // --- Date picker
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2005, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dob.text = '${picked.day}/${picked.month}/${picked.year}';
      _maybeMilestone();
      setState(() {});
    }
  }

  // --- Submit
  void _submit() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        setState(() => _isLoading = false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => SuccessScreen(
              userName: _name.text,
              avatar: _selectedAvatar,
              badges: _earnedBadges,
            ),
          ),
        );
      });
    } else {
      _shakeTooltip();
    }
  }

  // --- Password strength 0..1 and a color (red→green)
  double get _passwordStrength {
    final p = _password.text;
    if (p.isEmpty) return 0;
    int score = 0;
    if (p.length >= 6) score++;
    if (p.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(p)) score++;
    if (RegExp(r'[0-9]').hasMatch(p)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) score++;
    return (score / 5).clamp(0, 1).toDouble();
  }

  Color get _strengthColor {
    final s = _passwordStrength;
    if (s < 0.2) return Colors.red;
    if (s < 0.4) return Colors.orange;
    if (s < 0.6) return Colors.amber;
    if (s < 0.8) return Colors.lightGreen;
    return Colors.green;
  }

  String get _strengthLabel {
    final s = _passwordStrength;
    if (s < 0.2) return 'Very Weak';
    if (s < 0.4) return 'Weak';
    if (s < 0.6) return 'Okay';
    if (s < 0.8) return 'Strong';
    return 'Excellent';
  }

  // --- Progress across fields + avatar (0..1)
  double get _progress {
    int done = 0;
    if (_name.text.trim().isNotEmpty) done++;
    if (_email.text.trim().isNotEmpty && _email.text.contains('@') && _email.text.contains('.')) done++;
    if (_dob.text.trim().isNotEmpty) done++;
    if (_password.text.trim().length >= 6) done++;
    if (_selectedAvatar != null) done++;
    return done / 5;
  }

  String get _milestoneMessage {
    final pct = (_progress * 100).round();
    if (pct >= 100) return 'Ready for adventure! 🎉';
    if (pct >= 75)  return 'Almost done! 💪';
    if (pct >= 50)  return 'Halfway there! 🙌';
    if (pct >= 25)  return 'Great start! ✨';
    return 'Let’s begin!';
  }

  // --- Achievement badges (no assets; emoji-based)
  List<String> get _earnedBadges {
    final List<String> b = [];
    // Strong Password Master
    if (_passwordStrength >= 0.8) b.add('🏆 Strong Password Master');
    // Early Bird Special (before 12 PM system local time)
    final now = TimeOfDay.now();
    if (now.hour < 12) b.add('🌅 Early Bird Special');
    // Profile Completer
    if (_progress >= 1.0) b.add('🧩 Profile Completer');
    return b;
  }

  // --- Haptics & milestone feedback
  int _lastMilestoneBucket = 0; // 0, 25, 50, 75, 100
  void _maybeMilestone() {
    final pct = (_progress * 100).round();
    final bucket = (pct >= 100) ? 100 : (pct >= 75) ? 75 : (pct >= 50) ? 50 : (pct >= 25) ? 25 : 0;
    if (bucket != _lastMilestoneBucket) {
      _lastMilestoneBucket = bucket;
      HapticFeedback.lightImpact();
      if (mounted && bucket > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(_milestoneMessage),
            duration: const Duration(milliseconds: 900),
          ),
        );
        _bounceCtrl.forward(from: 0);
      }
    }
  }

  // --- Shake on invalid submit
  void _shakeTooltip() {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Fix the highlighted fields — you got this! 💡'),
        duration: Duration(milliseconds: 1200),
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _dob.dispose();
    _bounceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Your Account 🎉'),
        backgroundColor: Colors.deepPurple, elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            onChanged: _maybeMilestone, // live updates
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Progress tracker with bounce + message
                ScaleTransition(
                  scale: _scale,
                  child: _ProgressBar(progress: _progress, message: _milestoneMessage),
                ),
                const SizedBox(height: 24),
                _boxed(
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Adventure Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'What should we call you on this adventure?'
                        : null,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 16),
                _boxed(
                  TextFormField(
                    controller: _email,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'We need your email for adventure updates!';
                      }
                      if (!v.contains('@') || !v.contains('.')) {
                        return 'Oops! That doesn’t look like a valid email';
                      }
                      return null;
                    },
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(height: 16),
                _boxed(
                  TextFormField(
                    controller: _dob,
                    readOnly: true,
                    onTap: _pickDate,
                    decoration: InputDecoration(
                      labelText: 'Date of Birth',
                      prefixIcon: const Icon(Icons.calendar_today),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.date_range),
                        onPressed: _pickDate,
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'When did your adventure begin?' : null,
                  ),
                ),
                const SizedBox(height: 16),
                _boxed(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _password,
                        obscureText: !_showPassword,
                        decoration: InputDecoration(
                          labelText: 'Secret Password',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(_showPassword ? Icons.visibility : Icons.visibility_off),
                            onPressed: () =>
                                setState(() => _showPassword = !_showPassword),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Every adventurer needs a secret password!';
                          }
                          if (v.length < 6) {
                            return 'Make it stronger! At least 6 characters';
                          }
                          return null;
                        },
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: _passwordStrength,
                          minHeight: 10,
                          color: _strengthColor,
                          backgroundColor: Colors.black12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Password strength: $_strengthLabel',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Choose your avatar',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: _avatars.map((a) {
                    final selected = _selectedAvatar == a;
                    return ChoiceChip(
                      label: Text(a, style: const TextStyle(fontSize: 20)),
                      selected: selected,
                      onSelected: (_) {
                        setState(() => _selectedAvatar = a);
                        _maybeMilestone();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: _isLoading ? 60 : double.infinity,
                  height: 56,
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: _submit,
                          icon: const Icon(Icons.rocket_launch, color: Colors.white),
                          label: const Text(
                            'Start My Adventure',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _boxed(Widget child) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black12),
        ),
        child: child,
      );
}

// Reusable progress bar + message
class _ProgressBar extends StatelessWidget {
  final double progress; // 0..1
  final String message;
  const _ProgressBar({required this.progress, required this.message});

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(value: progress, minHeight: 10),
        const SizedBox(height: 8),
        Text('$message  •  $percent%', textAlign: TextAlign.center),
      ],
    );
  }
}
