

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'auth_service.dart';

class LoginAuth extends StatefulWidget {
  const LoginAuth({super.key});

  @override
  State<LoginAuth> createState() => _LoginAuthState();
}

class _LoginAuthState extends State<LoginAuth> {

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _pwController = TextEditingController();


  void login(BuildContext context) async {
    final authService = AuthService();
    try {
      await authService.signInWithEmailPassword(
        _emailController.text.trim(),
        _pwController.text.trim(),
      );

      /*Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => PageScreen(),
          ),
        );*/
    } catch (e) {

      print("An error ${e.toString()}");
    }

  }
  @override
  Widget build(BuildContext  context) {
    return Scaffold(
        body: Center(
          // Center is a layout widget. It takes a single child and positions it
          // in the middle of the parent.
          child: Padding(
              padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: MediaQuery
                      .of(context)
                      .padding
                      .top + 60,
                  bottom: MediaQuery
                      .of(context)
                      .padding
                      .bottom + 16),
              child:Column(
                children: [
                  SizedBox(height: 50,),
                  TextFormField(
                    controller: _emailController,
                    onTap: () {},
                    cursorColor: Colors.black,
                    style: Theme
                        .of(context)
                        .textTheme
                        .bodyLarge!
                        .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: "Enter Username",
                      /*contentPadding: const EdgeInsets.symmetric(horizontal: 16.0), // Add left padding here*/
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Theme
                              .of(context)
                              .primaryColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20,),
                  TextFormField(
                    controller: _pwController,
                    onTap: () {

                    },
                    cursorColor: Colors.black,
                    style: Theme
                        .of(context)
                        .textTheme
                        .bodyLarge!
                        .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      hintText: "Enter Password",
                      /*contentPadding: const EdgeInsets.symmetric(horizontal: 16.0), // Add left padding here*/
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Theme
                              .of(context)
                              .primaryColor,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20,),
                  InkWell(
                    onTap: () => login(context),
                    child: Container(
                      height: 50,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Theme
                            .of(context)
                            .primaryColor,
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      child: Center(
                        child: Text(
                          "Login",
                          style: Theme
                              .of(context)
                              .textTheme
                              .bodyLarge!
                              .copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                ],
              )
          ),

        )
    );
  }
}
