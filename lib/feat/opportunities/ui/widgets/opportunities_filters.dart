import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/const/app_text_styles.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/main_strings.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/responsive_extension.dart';
import '../../data/models/opportunity_filters.dart';
import '../../data/models/opportunity_model.dart';
import '../../logic/opportunities_cubit.dart';
import '../../logic/opportunities_state.dart';
import 'opportunity_chip.dart';

class OpportunitiesFilters extends StatefulWidget {
  const OpportunitiesFilters({super.key});

  @override
  State<OpportunitiesFilters> createState() => _OpportunitiesFiltersState();
}

class _OpportunitiesFiltersState extends State<OpportunitiesFilters> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _ausbildungLabel(AppStrings strings, AusbildungField field) {
    return switch (field) {
      AusbildungField.all => strings.fieldAll,
      AusbildungField.nursing => strings.fieldNursing,
      AusbildungField.it => strings.fieldIt,
      AusbildungField.hotel => strings.fieldHotel,
      AusbildungField.electric => strings.fieldElectric,
      AusbildungField.business => strings.fieldBusiness,
      AusbildungField.logistics => strings.fieldLogistics,
    };
  }

  String _remoteLabel(AppStrings strings, RemoteField field) {
    return switch (field) {
      RemoteField.callCenter => strings.fieldCallCenter,
      RemoteField.translation => strings.fieldTranslation,
      RemoteField.german => strings.fieldGerman,
    };
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final cubit = context.read<OpportunitiesCubit>();

    return BlocBuilder<OpportunitiesCubit, OpportunitiesState>(
      buildWhen: (previous, current) =>
          previous.kind != current.kind ||
          previous.ausbildungField != current.ausbildungField ||
          previous.remoteField != current.remoteField ||
          previous.withinDays != current.withinDays ||
          previous.egyptOnly != current.egyptOnly ||
          previous.query != current.query,
      builder: (context, state) {
        final isAusbildung = state.kind == OpportunityKind.ausbildung;

        final fieldChips = isAusbildung
            ? [
                for (final field in AusbildungField.values)
                  OpportunityChip(
                    label: _ausbildungLabel(strings, field),
                    selected:
                        state.ausbildungField == field &&
                        state.query.isEmpty &&
                        _controller.text.isEmpty,
                    onTap: () {
                      _controller.clear();
                      cubit.setAusbildungField(field);
                    },
                  ),
              ]
            : [
                for (final field in RemoteField.values)
                  OpportunityChip(
                    label: _remoteLabel(strings, field),
                    selected: state.remoteField == field,
                    onTap: () => cubit.setRemoteField(field),
                  ),
              ];

        final timeChips = [
          for (final days in OpportunityFilters.withinDaysOptions)
            OpportunityChip(
              label: strings.lastDays(days),
              selected: state.withinDays == days,
              onTap: () => cubit.setWithinDays(days),
            ),
          if (!isAusbildung)
            OpportunityChip(
              label: strings.egyptOnly,
              selected: state.egyptOnly,
              onTap: () => cubit.setEgyptOnly(!state.egyptOnly),
            ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isAusbildung) ...[
              _SearchField(
                controller: _controller,
                hint: strings.searchHint,
                onSubmitted: cubit.search,
              ),
              SizedBox(height: 12.h),
            ],
            _ChipRow(children: fieldChips),
            SizedBox(height: 8.h),
            _ChipRow(children: timeChips),
          ],
        );
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(18.r),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onSubmitted: onSubmitted,
        style: AppTextStyles.fieldText(context),
        cursorColor: palette.accent,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.fieldHint(context),
          filled: true,
          fillColor: palette.card.withValues(alpha: 0.7),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 14.h,
          ),
          border: border(palette.border),
          enabledBorder: border(palette.border),
          focusedBorder: border(palette.accent, 1.6),
        ),
      ),
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        physics: const BouncingScrollPhysics(),
        itemCount: children.length,
        separatorBuilder: (context, index) => SizedBox(width: 8.w),
        itemBuilder: (context, index) => children[index],
      ),
    );
  }
}
