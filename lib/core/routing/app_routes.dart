// import '../network/api_endpoints.dart';

// class AppRoutes {
//   AppRoutes._();

//   static const String splash = '/splash';
//   static const String onboarding = '/onboarding';
//   static const String roleSelection = '/role-selection';
//   static const String login = '/login';
//   static const String customerSignup = '/signup/customer';
//   static const String merchantSignup = '/signup/merchant';
//   static const String courierSignup = '/signup/courier';
//   static const String customerHome = '/home/customer';
//   static const String merchantHome = '/home/merchant';
//   static const String courierHome = '/home/courier';
//   static const String productDetails = '/product-details';
//   static const String checkout = '/checkout';

//   static String homeForRole(String role) {
//     return switch (role) {
//       ApiRoles.customer => customerHome,
//       ApiRoles.seller => merchantHome,
//       ApiRoles.driver => courierHome,
//       _ => login,
//     };
//   }
// }
