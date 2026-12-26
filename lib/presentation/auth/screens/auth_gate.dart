import 'package:flutter/material.dart';
import '../../../app/di.dart';
import '../../home/screens/home_screen.dart';
import '../services/auth_service.dart';
import 'register_screen.dart';

/// Muestra el registro si todavía no hay usuario; si no, el inicio.
class AuthGate extends StatefulWidget {
  final AppDependencies deps;

  const AuthGate({super.key, required this.deps});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AuthService _authService = AuthService(
    checkUsersExistUseCase: widget.deps.checkUsersExist,
    createUserUseCase: widget.deps.createUser,
  );

  bool _isLoading = true;
  bool _needsRegistration = false;

  @override
  void initState() {
    super.initState();
    _checkUser();
  }

  Future<void> _checkUser() async {
    final hasUsers = await _authService.hasRegisteredUsers();
    if (!mounted) return;
    setState(() {
      _needsRegistration = !hasUsers;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_needsRegistration) {
      return RegisterScreen(
        authService: _authService,
        onRegisterComplete: () => setState(() => _needsRegistration = false),
      );
    }

    return HomeScreen(key: const ValueKey('home'), deps: widget.deps);
  }
}
