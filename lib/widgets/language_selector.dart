import 'package:flutter/material.dart';
import '../services/user_stats_manager.dart';

class LanguageSelector extends StatefulWidget {
  final void Function(String code)? onChanged;
  final String? initialCode; // optional initial value

  const LanguageSelector({super.key, this.onChanged, this.initialCode});

  @override
  _LanguageSelectorState createState() => _LanguageSelectorState();
}

class _LanguageSelectorState extends State<LanguageSelector> {
  String? _selectedCode;
  late final List<Map<String, String>> _langs;

  @override
  void initState() {
    super.initState();
    _langs = UserStatsManager.getSupportedLanguages();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final pref = widget.initialCode ?? await UserStatsManager.getPreferredLanguage();
    setState(() {
      _selectedCode = pref ?? _langs.first['code'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButton<String>(
      value: _selectedCode,
      isExpanded: true,
      items: _langs.map((l) {
        return DropdownMenuItem<String>(
          value: l['code'],
          child: Text(l['name'] ?? l['code']!),
        );
      }).toList(),
      onChanged: (val) async {
        if (val == null) return;
        setState(() => _selectedCode = val);
        await UserStatsManager.setPreferredLanguage(val);
        if (widget.onChanged != null) widget.onChanged!(val);
      },
    );
  }
}
