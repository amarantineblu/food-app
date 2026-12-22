// ignore_for_file: unused_import, unnecessary_null_comparison, avoid_print, avoid_unnecessary_containers, unused_local_variable, use_build_context_synchronously
// ignore_for_file: depend_on_referenced_packages

import 'package:app_1/core/constants/app_constants.dart';
import 'package:app_1/features/store/application/store_controller.dart';
import 'package:app_1/features/store/presentation/pages/homepage.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:app_1/features/auth/presentation/pages/register_page.dart';
import 'package:provider/provider.dart';

import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_1/features/auth/data/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _auth = AuthService();
  final _formKey = GlobalKey<FormState>();
  String email = '';
  String password = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
            heightFactor: 1.0,
            child: Column(
              children: [
                Text(
                  'Login',
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: AppConstants.headingFontSize,
                    fontWeight: AppConstants.boldFontWeight,
                    color: Colors.white,
                  ),
                ),
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        decoration: AppConstants.authInputDecoration.copyWith(
                          hintText: 'Please input your email',
                          labelText: 'Email',
                        ),
                        validator: (value) {
                          if (!value!.contains('@') ||
                              value == null ||
                              value.isEmpty) {
                            return 'Please input a valid email';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          email = value!;
                        },
                      ),

                      TextFormField(
                        decoration: InputDecoration(labelText: 'Password'),
                        obscureText: true,
                        onSaved: (value) {
                          password = value!;
                        },
                      ),
                      ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();
                            // print({'email : $email', 'password: $password'});
                            loginUser(email, password, context);
                          }
                        },
                        child: Text('Login'),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          // _formKey.currentState!.save();
                          // // print({'email : $email', 'password: $password'});
                          // loginUser(email, password, context);
                          dynamic result = await _auth.signInAnonymously();
                          if (result == null) {
                            print('error signin in');
                          } else {
                            print('signed in');
                            print(result.uid);
                          }
                        },
                        child: Text('Login Anonymously'),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {},
                              child: Icon(Icons.mark_email_read_sharp),
                            ),
                          ),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {},
                              child: Icon(Icons.apple_rounded),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Already have an account?',
                          style: TextStyle(color: Colors.grey),
                        ),
                        TextSpan(
                          text: ' Register',
                          style: TextStyle(color: Colors.white),
                          recognizer:
                              TapGestureRecognizer()
                                ..onTap = () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => RegisterPage(),
                                    ),
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

loginUser(String email, String password, BuildContext context) async {
  try {
    // 192.168.142.57
    final url = Uri.parse(
      "http::/localhost/dashboard/flutter_food_app/auth/login.php",
    );
    final response = await http.post(
      url,
      headers: {"Content-Type": 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    // print(response.statusCode);
    if (response.statusCode == 200) {
      context.read<DemoStore>().setCurrentUserEmail(email);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    }
  } catch (e) {
    print('Request Failed: $e');
  }
}
