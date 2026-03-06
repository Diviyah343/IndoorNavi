import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';
import '../screens/login_screen.dart';
import '../screens/admin_dashboard.dart';
import '../screens/professor_dashboard.dart';
import '../screens/student_dashboard.dart';
import '../screens/guest_screen.dart';

class AppRouter {
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String admin = '/admin';
  static const String professor = '/professor';
  static const String student = '/student';
  static const String visitor = '/visitor';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
      
      case dashboard:
        return MaterialPageRoute(
          builder: (_) => const DashboardWrapper(),
          settings: settings,
        );
      
      default:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );
    }
  }
}

class DashboardWrapper extends StatelessWidget {
  const DashboardWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.currentUser;
        
        if (user == null) {
          return const LoginScreen();
        }

        switch (user.role) {
          case UserRole.admin:
            return const AdminDashboard();
          case UserRole.professor:
            return const ProfessorDashboard();
          case UserRole.internalStudent:
            return const StudentDashboard();
          case UserRole.externalStudent:
          case UserRole.guest:
            return const GuestScreen();
          default:
            return const LoginScreen();
        }
      },
    );
  }
}
