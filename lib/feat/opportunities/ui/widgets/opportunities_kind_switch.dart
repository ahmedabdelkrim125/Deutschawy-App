import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/main_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/opportunity_model.dart';
import '../../logic/opportunities_cubit.dart';
import '../../logic/opportunities_state.dart';

class OpportunitiesKindSwitch extends StatelessWidget {
  const OpportunitiesKindSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = context.strings;
    final cubit = context.read<OpportunitiesCubit>();
    final radius = BorderRadius.circular(22.r);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: BlocBuilder<OpportunitiesCubit, OpportunitiesState>(
        buildWhen: (previous, current) => previous.kind != current.kind,
        builder: (context, state) {
          final isAusbildung = state.kind == OpportunityKind.ausbildung;

          return Container(
            height: 54.h,
            padding: EdgeInsets.all(4.r),
            decoration: BoxDecoration(
              color: palette.card.withValues(alpha: 0.7),
              borderRadius: radius,
              border: Border.all(color: palette.border),
            ),
            child: Stack(
              children: [
                AnimatedAlign(
                  alignment: AlignmentDirectional(isAusbildung ? -1.0 : 1.0, 0),
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutBack,
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    child: Container(
                      decoration: BoxDecoration(
                        color: palette.accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(
                          color: palette.accent.withValues(alpha: 0.55),
                          width: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    _Segment(
                      label: strings.kindAusbildung,
                      selected: isAusbildung,
                      onTap: () => cubit.setKind(OpportunityKind.ausbildung),
                    ),
                    _Segment(
                      label: strings.kindRemote,
                      selected: !isAusbildung,
                      onTap: () => cubit.setKind(OpportunityKind.remote),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: AppTextStyles.caption(context).copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? palette.text : palette.textSecondary,
                ),
                child: Text(label, maxLines: 1),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
