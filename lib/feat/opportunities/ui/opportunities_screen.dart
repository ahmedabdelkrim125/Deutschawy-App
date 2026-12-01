import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/localization/main_strings.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/responsive_extension.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../data/repo/opportunities_repo.dart';
import '../logic/opportunities_cubit.dart';
import '../logic/opportunities_state.dart';
import 'widgets/opportunities_filters.dart';
import 'widgets/opportunities_header.dart';
import 'widgets/opportunities_kind_switch.dart';
import 'widgets/opportunities_status.dart';
import 'widgets/opportunity_card.dart';

class OpportunitiesScreen extends StatelessWidget {
  const OpportunitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OpportunitiesCubit>(
      create: (_) => OpportunitiesCubit(OpportunitiesRepo())..load(),
      child: const _OpportunitiesView(),
    );
  }
}

class _OpportunitiesView extends StatelessWidget {
  const _OpportunitiesView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OpportunitiesCubit>();
    final palette = context.colors;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: AdaptiveContentWrapper(
          child: RefreshIndicator(
            color: palette.accent,
            backgroundColor: palette.card,
            onRefresh: cubit.load,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                const SliverToBoxAdapter(child: OpportunitiesHeader()),
                const SliverToBoxAdapter(child: OpportunitiesKindSwitch()),
                SliverToBoxAdapter(child: SizedBox(height: 14.h)),
                const SliverToBoxAdapter(child: OpportunitiesFilters()),
                SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                BlocBuilder<OpportunitiesCubit, OpportunitiesState>(
                  builder: (context, state) => _content(context, state),
                ),
                SliverToBoxAdapter(child: SizedBox(height: 130.h)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, OpportunitiesState state) {
    final strings = context.strings;
    final cubit = context.read<OpportunitiesCubit>();
    final palette = context.colors;

    switch (state.status) {
      case OpportunitiesStatus.loading:
        return const SliverToBoxAdapter(child: OpportunitiesSkeleton());
      case OpportunitiesStatus.failure:
        return SliverToBoxAdapter(
          child: OpportunitiesMessage(
            icon: SolarIconsBold.dangerCircle,
            title: strings.errorTitle,
            message: strings.errorMessage,
            onRetry: cubit.load,
          ),
        );
      case OpportunitiesStatus.success:
        if (state.items.isEmpty) {
          return SliverToBoxAdapter(
            child: OpportunitiesMessage(
              icon: SolarIconsBold.infoCircle,
              title: strings.emptyTitle,
              message: strings.emptyMessage,
            ),
          );
        }
        return SliverList.builder(
          itemCount: state.items.length + (state.staleCache ? 1 : 0),
          itemBuilder: (context, index) {
            if (state.staleCache && index == 0) {
              return Container(
                margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                padding: EdgeInsets.symmetric(horizontal: 13.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(13.r),
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 17.r,
                      color: palette.textSecondary,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        strings.cachedOffline,
                        style: TextStyle(
                          color: palette.textSecondary,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            return FadeSlideIn(
              index: math.min(index - (state.staleCache ? 1 : 0), 6),
              child: OpportunityCard(
                item: state.items[index - (state.staleCache ? 1 : 0)],
              ),
            );
          },
        );
    }
  }
}
