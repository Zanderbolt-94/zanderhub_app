import 'package:flutter/material.dart';
import 'package:zanderhub/widgets_UI/custom_button.dart';
import 'package:zanderhub/widgets_UI/custom_input_field.dart';

// Firebase
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zanderhub/widgets_UI/header_icon_title.dart';

// Firebase Auth Object
final _firebase = FirebaseAuth.instance;

class Auth extends StatefulWidget {
  const Auth({super.key});

  @override
  State<Auth> createState() => _AuthState();
}

class _AuthState extends State<Auth> {
  final _form = GlobalKey<FormState>();
  var _isLogin = true;
  var _isLoading = false;

  var _enteredEmail = "";
  var _enteredPassword = "";

  void _submit() async {
    // Validación del formulario
    final isValid = _form.currentState!.validate();

    if (!isValid) {
      return; //Error de validación
    }

    // Si todo está en orden...
    _form.currentState!.save();

    try {
      if (_isLogin) {
        // Log users In
        await _firebase.signInWithEmailAndPassword(
          email: _enteredEmail,
          password: _enteredPassword,
        );
      } else {
        // Sign up mode
        await _firebase.createUserWithEmailAndPassword(
          email: _enteredEmail,
          password: _enteredPassword,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (error.code == "email-already-in-use") {
        // ...
      }
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).clearSnackBars();
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Authentication failed.')),
      );
    }
  }

  // Declarar el controlador para la contraseña principal
  final _passwordController = TextEditingController();

  // Liberar el controlador cuando el widget se destruye
  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  // Cambiar Sign up or Log in
  void _toggleAuthMode() async {
    // 1. Iniciar el estado de carga y redibujar (mostrar el cargador)
    setState(() {
      _isLoading = true;
    });

    // 2. Esperar 0.2 segundos
    await Future.delayed(const Duration(milliseconds: 200));

    // 3. Terminar el estado de carga y cambiar la vista de Login/Sign Up
    setState(() {
      _isLogin = !_isLogin;
      _isLoading = false;
      _passwordController.clear();
    });
  }

  // Validations functions
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, introduce tu correo electrónico.';
    }
    // Expresión regular simple para validar el formato de correo electrónico
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Introduce un formato de correo electrónico válido.';
    }
    return null; // El valor es válido
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, introduce tu contraseña.';
    }
    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }
    return null; // El valor es válido
  }

  String? _validateVerifyPassword(String? value) {
    // Primero, asegura que el campo no esté vacío (reutiliza lógica de validación básica)
    if (value == null || value.isEmpty) {
      return 'Por favor, repite la contraseña.';
    }

    // 1. Obtiene el valor de la contraseña principal a través del controlador
    final primaryPassword = _passwordController.text;

    // 2. Compara los dos valores
    if (value != primaryPassword) {
      return 'Las contraseñas no coinciden.';
    }

    return null; // Las contraseñas son iguales
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryGreen = Colors.green.shade700;
    final Color subtleColor = Colors.grey.shade400;

    // WIDGET CONDICIONAL: Si está cargando, muestra el CircularProgressIndicator
    if (_isLoading) {
      return Center(child: CircularProgressIndicator(color: primaryGreen));
    }

    // WDIGET CARGDADO: Si no está cargando, muestra el formulario
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _form,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // 1. Elemento: Círculo con Icono de Candado
              HeaderIconTitle(
                title: _isLogin ? "Welcome back" : "Create account",
                iconColor: Theme.of(context).primaryColor,
                icon: Icons.lock,
                circleColor: Colors.green.shade100,
              ),
              const SizedBox(height: 16),
              // 2. Input: Email
              CustomInputField(
                labelText: "Email",
                icon: Icons.email_outlined,
                primaryGreen: primaryGreen,
                subtleColor: subtleColor,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
                onSaved: (newValue) {
                  _enteredEmail = newValue!;
                },
              ),
              // 3. Input: Contraseña principal
              CustomInputField(
                labelText: "Password",
                icon: Icons.key,
                primaryGreen: primaryGreen,
                subtleColor: subtleColor,
                isPassword: true,
                validator: _validatePassword,
                controller: _passwordController,
                onSaved: (newValue) {
                  _enteredPassword = newValue!;
                },
              ),
              // 3.1 Input: Contraseña Repetir (Solo en Crear cuenta)
              if (!_isLogin)
                CustomInputField(
                  labelText: "Verify Password",
                  icon: Icons.key,
                  primaryGreen: primaryGreen,
                  subtleColor: subtleColor,
                  isPassword: true,
                  validator: _validateVerifyPassword,
                ),
              // 4. Botón: Log In
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: CustomButton(
                  text: _isLogin ? "Log in" : "Sign up",
                  onPressed: _submit,
                  primaryColor: primaryGreen,
                ),
              ),
              //5.Texto para cambiar el estado
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: GestureDetector(
                  onTap: _toggleAuthMode,
                  child: Text(
                    // Texto para cambiar entre Sign up o Log in
                    _isLogin
                        ? "Don't have an account yet? \n Sign up"
                        : "Already have an account? \n Log in",
                    style: TextStyle(
                      color: subtleColor,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
