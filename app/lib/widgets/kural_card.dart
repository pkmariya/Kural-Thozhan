import 'package:flutter/material.dart';
import '../main.dart';
import '../models/kural.dart';

/// Displays a single Kural: Tamil couplet, English verse and meaning.
class KuralCard extends StatelessWidget {
  final SearchResult result;
  final bool primary;
  const KuralCard({super.key, required this.result, this.primary = false});

  @override
  Widget build(BuildContext context) {
    final k = result.kural;
    final topic = result.topic;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(primary ? 20 : 16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: primary ? kSaffron.withOpacity(0.55) : const Color(0xFFEADFC9),
          width: primary ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(primary ? 0.06 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- header: number + topic chip ---
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: kSaffron.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('குறள் ${k.number}',
                    style: const TextStyle(
                        color: kMaroon,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
              ),
              const SizedBox(width: 8),
              if (topic != null)
                Expanded(
                  child: Text(
                    '${topic.nameTamil} · ${topic.translation}',
                    style: const TextStyle(
                        color: kMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // --- Tamil couplet ---
          Text(
            k.tamilText,
            style: TextStyle(
              fontSize: primary ? 22 : 19,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: kMaroon,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFEADFC9)),
          const SizedBox(height: 12),

          // --- English verse ---
          _Label('English'),
          const SizedBox(height: 4),
          Text(
            k.couplet.isNotEmpty ? k.couplet : k.translation,
            style: TextStyle(
              fontSize: primary ? 16 : 15,
              height: 1.45,
              fontStyle: FontStyle.italic,
              color: kInk,
            ),
          ),
          const SizedBox(height: 14),

          // --- Meaning ---
          _Label('Meaning'),
          const SizedBox(height: 4),
          Text(
            k.explanation,
            style: const TextStyle(fontSize: 14.5, height: 1.5, color: kInk),
          ),

          if (primary) ...[
            const SizedBox(height: 14),
            _Label('பொருள் (Tamil)'),
            const SizedBox(height: 4),
            Text(
              k.meaningTamil,
              style: const TextStyle(
                  fontSize: 14.5, height: 1.55, color: Color(0xFF4A443A)),
            ),
          ],
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 11,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w700,
        color: kSaffron,
      ),
    );
  }
}
