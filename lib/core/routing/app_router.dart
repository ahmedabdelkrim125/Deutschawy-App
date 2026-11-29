// import 'package:arab_ora_app/feats/auth/signup/customer_signup_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';

// import '../di/injection.dart';
// import 'app_routes.dart';
// import '../../feats/auth/data/logic/auth_cubit.dart';
// import '../../feats/auth/login/login_screen.dart';
// import '../../feats/auth/role_selection/widgets/role_selection_screen.dart';
// import '../../feats/auth/signup/courier_signup_screen.dart';
// import '../../feats/auth/signup/merchant_signup_screen.dart';
// import '../../feats/home/shell/role_shell.dart';
// import '../../feats/home/shell/role_tabs.dart';
// import '../../feats/orders/checkout/checkout_page.dart';
// import '../../feats/orders/data/models/checkout_args.dart';
// import '../../feats/onboarding/onboarding_page.dart';
// import '../../feats/products/data/models/product_model.dart';
// import '../../feats/products/details/product_details_page.dart';
// import '../../feats/splash/splash_page.dart';

// class AppRouter {
//   AppRouter._();

//   static Route<dynamic> onGenerateRoute(RouteSettings settings) {
//     switch (settings.name) {
//       case AppRoutes.onboarding:
//         return _fade(const OnboardingPage(), settings);
//       case AppRoutes.roleSelection:
//         return _slideFade(const RoleSelectionScreen(), settings);
//       case AppRoutes.login:
//         return _slideFade(_authScope(const LoginScreen()), settings);
//       case AppRoutes.customerSignup:
//         return _slideFade(_authScope(const CustomerSignupScreen()), settings);
//       case AppRoutes.merchantSignup:
//         return _slideFade(_authScope(const MerchantSignupScreen()), settings);
//       case AppRoutes.courierSignup:
//         return _slideFade(_authScope(const CourierSignupScreen()), settings);
//       case AppRoutes.customerHome:
//         return _fade(RoleShell(tabs: RoleTabs.customer()), settings);
//       case AppRoutes.merchantHome:
//         return _fade(RoleShell(tabs: RoleTabs.merchant()), settings);
//       case AppRoutes.courierHome:
//         return _fade(RoleShell(tabs: RoleTabs.courier()), settings);
//       case AppRoutes.productDetails:
//         final product = settings.arguments;
//         if (product is ProductModel) {
//           return _hero(ProductDetailsPage(product: product), settings);
//         }
//         return _fade(const SplashPage(), settings);
//       case AppRoutes.checkout:
//         final args = settings.arguments;
//         if (args is CheckoutArgs) {
//           return _slideFade(CheckoutPage(args: args), settings);
//         }
//         return _fade(const SplashPage(), settings);
//       case AppRoutes.splash:
//       default:
//         return _fade(const SplashPage(), settings);
//     }
//   }

//   static Widget _authScope(Widget child) {
//     return BlocProvider<AuthCubit>(
//       create: (_) => getIt<AuthCubit>(),
//       child: child,
//     );
//   }

//   static PageRoute<dynamic> _fade(Widget page, RouteSettings settings) {
//     return PageRouteBuilder<dynamic>(
//       settings: settings,
//       transitionDuration: const Duration(milliseconds: 600),
//       pageBuilder: (context, animation, secondaryAnimation) => page,
//       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         return FadeTransition(opacity: animation, child: child);
//       },
//     );
//   }

//   static PageRoute<dynamic> _hero(Widget page, RouteSettings settings) {
//     return PageRouteBuilder<dynamic>(
//       settings: settings,
//       transitionDuration: const Duration(milliseconds: 500),
//       reverseTransitionDuration: const Duration(milliseconds: 420),
//       pageBuilder: (context, animation, secondaryAnimation) => page,
//       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         return FadeTransition(
//           opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
//           child: child,
//         );
//       },
//     );
//   }

//   static PageRoute<dynamic> _slideFade(Widget page, RouteSettings settings) {
//     final curve = CurveTween(curve: Curves.easeOutCubic);
//     final offset = Tween<Offset>(
//       begin: const Offset(0, 0.06),
//       end: Offset.zero,
//     );

//     return PageRouteBuilder<dynamic>(
//       settings: settings,
//       transitionDuration: const Duration(milliseconds: 450),
//       pageBuilder: (context, animation, secondaryAnimation) => page,
//       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         return FadeTransition(
//           opacity: animation.drive(curve),
//           child: SlideTransition(
//             position: animation.drive(offset.chain(curve)),
//             child: child,
//           ),
//         );
//       },
//     );
//   }
// }
