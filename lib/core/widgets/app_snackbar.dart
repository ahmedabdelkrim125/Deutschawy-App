// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:solar_icons/solar_icons.dart';
// import 'package:arab_ora_app/core/const/app_colors.dart';
// import 'package:arab_ora_app/core/const/app_text_styles.dart';
// import 'package:arab_ora_app/core/theme/app_palette.dart';
// import 'package:arab_ora_app/core/utils/responsive_extension.dart';

// enum SnackType {
//   success(AppColors.tealLight, SolarIconsBold.checkCircle),
//   error(AppColors.error, SolarIconsBold.dangerCircle),
//   warning(AppColors.orange, SolarIconsBold.dangerTriangle),
//   info(AppColors.customerAccent, SolarIconsBold.infoCircle);

//   const SnackType(this.color, this.icon);

//   final Color color;
//   final IconData icon;
// }

// class AppSnackBar {
//   AppSnackBar._();

//   static OverlayEntry? _current;

//   static void show(
//     BuildContext context, {
//     required SnackType type,
//     required String title,
//     required String message,
//     Duration duration = const Duration(seconds: 4),
//   }) {
//     final overlay = Overlay.maybeOf(context, rootOverlay: true);
//     if (overlay == null) return;

//     _current?.remove();
//     _current = null;

//     if (type == SnackType.success) {
//       HapticFeedback.lightImpact();
//     } else {
//       HapticFeedback.mediumImpact();
//     }

//     late final OverlayEntry entry;
//     var removed = false;

//     entry = OverlayEntry(
//       builder: (_) => _TopSnack(
//         type: type,
//         title: title,
//         message: message,
//         duration: duration,
//         onDismissed: () {
//           if (removed) return;
//           removed = true;
//           if (_current == entry) _current = null;
//           entry.remove();
//         },
//       ),
//     );

//     _current = entry;
//     overlay.insert(entry);
//   }

//   static void success(BuildContext context, String title, String message) {
//     show(context, type: SnackType.success, title: title, message: message);
//   }

//   static void error(BuildContext context, String title, String message) {
//     show(context, type: SnackType.error, title: title, message: message);
//   }

//   static void warning(BuildContext context, String title, String message) {
//     show(context, type: SnackType.warning, title: title, message: message);
//   }

//   static void info(BuildContext context, String title, String message) {
//     show(context, type: SnackType.info, title: title, message: message);
//   }
// }

// class _TopSnack extends StatefulWidget {
//   final SnackType type;
//   final String title;
//   final String message;
//   final Duration duration;
//   final VoidCallback onDismissed;

//   const _TopSnack({
//     required this.type,
//     required this.title,
//     required this.message,
//     required this.duration,
//     required this.onDismissed,
//   });

//   @override
//   State<_TopSnack> createState() => _TopSnackState();
// }

// class _TopSnackState extends State<_TopSnack> with TickerProviderStateMixin {
//   late final AnimationController _enter = AnimationController(
//     vsync: this,
//     duration: const Duration(milliseconds: 520),
//     reverseDuration: const Duration(milliseconds: 320),
//   );
//   late final AnimationController _progress = AnimationController(
//     vsync: this,
//     duration: widget.duration,
//   );
//   late final Animation<Offset> _slide =
//       Tween<Offset>(begin: const Offset(0, -1.6), end: Offset.zero).animate(
//         CurvedAnimation(
//           parent: _enter,
//           curve: Curves.easeOutBack,
//           reverseCurve: Curves.easeInCubic,
//         ),
//       );

//   bool _closing = false;

//   @override
//   void initState() {
//     super.initState();
//     _enter.forward();
//     _progress.forward().whenComplete(_close);
//   }

//   Future<void> _close() async {
//     if (_closing || !mounted) return;
//     _closing = true;
//     _progress.stop();
//     await _enter.reverse();
//     widget.onDismissed();
//   }

//   @override
//   void dispose() {
//     _enter.dispose();
//     _progress.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final palette = context.colors;
//     final accent = widget.type.color;
//     final radius = BorderRadius.circular(22.r);

//     return Positioned(
//       top: 0,
//       left: 0,
//       right: 0,
//       child: SafeArea(
//         bottom: false,
//         child: Padding(
//           padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
//           child: SlideTransition(
//             position: _slide,
//             child: FadeTransition(
//               opacity: _enter,
//               child: GestureDetector(
//                 onTap: _close,
//                 onVerticalDragEnd: (details) {
//                   if ((details.primaryVelocity ?? 0) < -150) _close();
//                 },
//                 child: Material(
//                   color: Colors.transparent,
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: palette.card,
//                       borderRadius: radius,
//                       border: Border.all(color: accent.withValues(alpha: 0.4)),
//                       boxShadow: [
//                         BoxShadow(
//                           color: accent.withValues(alpha: 0.28),
//                           blurRadius: 28,
//                           offset: const Offset(0, 12),
//                         ),
//                       ],
//                     ),
//                     child: ClipRRect(
//                       borderRadius: radius,
//                       child: DecoratedBox(
//                         decoration: BoxDecoration(
//                           gradient: LinearGradient(
//                             begin: AlignmentDirectional.centerStart,
//                             end: AlignmentDirectional.centerEnd,
//                             colors: [
//                               accent.withValues(alpha: 0.16),
//                               accent.withValues(alpha: 0),
//                             ],
//                           ),
//                         ),
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Padding(
//                               padding: EdgeInsets.fromLTRB(
//                                 14.w,
//                                 14.h,
//                                 14.w,
//                                 12.h,
//                               ),
//                               child: Row(
//                                 spacing: 12.w,
//                                 children: [
//                                   _IconBadge(
//                                     color: accent,
//                                     icon: widget.type.icon,
//                                   ),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       mainAxisSize: MainAxisSize.min,
//                                       spacing: 2.h,
//                                       children: [
//                                         Text(
//                                           widget.title,
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: AppTextStyles.cardTitle(
//                                             context,
//                                           ).copyWith(fontSize: 16.sp),
//                                         ),
//                                         Text(
//                                           widget.message,
//                                           maxLines: 3,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: AppTextStyles.caption(
//                                             context,
//                                           ).copyWith(height: 1.5),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             AnimatedBuilder(
//                               animation: _progress,
//                               builder: (context, _) {
//                                 return Align(
//                                   alignment: AlignmentDirectional.centerStart,
//                                   child: FractionallySizedBox(
//                                     widthFactor: 1 - _progress.value,
//                                     child: Container(
//                                       height: 3.h,
//                                       color: accent,
//                                     ),
//                                   ),
//                                 );
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _IconBadge extends StatelessWidget {
//   final Color color;
//   final IconData icon;

//   const _IconBadge({required this.color, required this.icon});

//   @override
//   Widget build(BuildContext context) {
//     return TweenAnimationBuilder<double>(
//       tween: Tween<double>(begin: 0.4, end: 1),
//       duration: const Duration(milliseconds: 650),
//       curve: Curves.elasticOut,
//       builder: (context, scale, child) {
//         return Transform.scale(scale: scale, child: child);
//       },
//       child: Container(
//         width: 46.r,
//         height: 46.r,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           color: color.withValues(alpha: 0.16),
//         ),
//         child: Icon(icon, color: color, size: 26.r),
//       ),
//     );
//   }
// }
