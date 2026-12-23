import 'package:flutter/material.dart';

import '../../../../design/elfan_typography.dart';
import '../dashboard_copy.dart';
import '../dashboard_layout.dart';
import '../dashboard_models.dart';
import '../../../../design/elfan_colors.dart';
import 'dashboard_card.dart';

/// Panel E — a Qur'an verse, hadith, or ulama advice from ELFAN Core,
/// 560 × 342.
///
/// The quote is the one panel with its own typographic voice: a serif italic
/// pull quote with generous line height, set below a quiet quotation glyph and
/// closed by a short mint rule and the source.
class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key, required this.state, required this.data});

  final CardDataState state;
  final InspiringQuote data;

  @override
  Widget build(BuildContext context) {
    final type = ElfanTypeScale.tv;
    return Slide2Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Slide2SectionHeader(
            icon: Icons.format_quote,
            title: DashboardCopy.cardQuote,
          ),
          const SizedBox(height: DashboardLayout.sectionHeaderGap),
          Expanded(
            child: Slide2CardBody(
              state: state,
              emptyMessage: DashboardCopy.emptyQuote,
              emptyIcon: Icons.format_quote,
              ready: () => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.format_quote,
                    size: 38,
                    color: ElfanColors.primary,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    data.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontFamilyFallback: ['Noto Serif', 'serif'],
                      fontSize: 29,
                      height: 1.42,
                      color: ElfanColors.text,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 22,
                        height: 2,
                        decoration: const BoxDecoration(
                          color: ElfanColors.primary,
                          borderRadius: BorderRadius.all(Radius.circular(999)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          data.source,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type
                              .style(
                                TextRole.caption,
                                color: ElfanColors.textMuted,
                                height: 1.1,
                              )
                              .copyWith(fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
