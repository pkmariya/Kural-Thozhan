import 'package:flutter/material.dart';
import '../main.dart';
import '../models/kural.dart';
import '../services/kural_repository.dart';
import '../services/search_service.dart';
import '../widgets/kural_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = TextEditingController();
  late final SearchService _search =
      SearchService(KuralRepository.instance);

  List<SearchResult> _results = const [];
  bool _searched = false;

  // A few example chips to guide the user.
  static const _examples = [
    'Education',
    'Love',
    'Governance',
    'Kindness',
    'Friendship',
    'Anger',
  ];

  void _runSearch([String? preset]) {
    final q = (preset ?? _controller.text).trim();
    if (preset != null) _controller.text = preset;
    FocusScope.of(context).unfocus();
    setState(() {
      _results = _search.search(q);
      _searched = true;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- Thiruvalluvar image (top, centre) ----
              Center(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: kSaffron.withOpacity(0.25),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/thiruvalluvar.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ---- Title ----
              const Text(
                'குறள் காட்டும் வழி!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: kMaroon,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Ask a word or a question · ஒரு சொல் அல்லது கேள்வி',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: kMuted),
              ),
              const SizedBox(height: 20),

              // ---- Search box ----
              _SearchField(
                controller: _controller,
                onSubmit: _runSearch,
              ),
              const SizedBox(height: 12),

              // ---- Example chips ----
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final e in _examples)
                    ActionChip(
                      label: Text(e),
                      backgroundColor: kCard,
                      side: const BorderSide(color: Color(0xFFEADFC9)),
                      labelStyle: const TextStyle(
                          color: kMaroon, fontWeight: FontWeight.w600),
                      onPressed: () => _runSearch(e),
                    ),
                ],
              ),
              const SizedBox(height: 24),

              // ---- Results ----
              ..._buildResults(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildResults() {
    if (!_searched) {
      return [
        const _Hint(
          icon: Icons.auto_stories_outlined,
          text:
              'Type a topic like “Education” or a question like “What is good governance?” to find the wisdom of Thiruvalluvar.',
        ),
      ];
    }
    if (_results.isEmpty) {
      return [
        const _Hint(
          icon: Icons.search_off,
          text:
              'No matching Kural found. Try a simpler word — for example “love”, “wealth”, “anger” or “friendship”.',
        ),
      ];
    }

    final widgets = <Widget>[
      KuralCard(result: _results.first, primary: true),
    ];
    if (_results.length > 1) {
      widgets.add(const Padding(
        padding: EdgeInsets.only(top: 6, bottom: 10),
        child: Text('More related Kurals',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: kMuted,
                letterSpacing: 0.3)),
      ));
      widgets.addAll(
        _results.skip(1).map((r) => KuralCard(result: r)),
      );
    }
    return widgets;
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final void Function([String?]) onSubmit;
  const _SearchField({required this.controller, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSubmit(),
      decoration: InputDecoration(
        hintText: 'e.g. Education, Love, Governance…',
        filled: true,
        fillColor: kCard,
        prefixIcon: const Icon(Icons.search, color: kSaffron),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(6),
          child: FilledButton(
            onPressed: () => onSubmit(),
            style: FilledButton.styleFrom(
              backgroundColor: kSaffron,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Find'),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFEADFC9)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: kSaffron, width: 1.5),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Hint({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, size: 40, color: kSaffron.withOpacity(0.5)),
          const SizedBox(height: 12),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kMuted, height: 1.5, fontSize: 14)),
        ],
      ),
    );
  }
}
