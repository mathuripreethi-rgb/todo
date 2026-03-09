// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controller/auth_controller.dart';
// import 'home_view.dart';
//
// class LoginView extends StatelessWidget {
//
//   final AuthController controller =
//   Get.put(AuthController());
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//
//       appBar: AppBar(
//         title: Text("Login"),
//       ),
//
//       body: Center(
//
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//
//             ElevatedButton.icon(
//
//               icon: Icon(Icons.login),
//               label: Text("Sign in with Google"),
//
//               onPressed: () async {
//
//                 final user =
//                 await controller.signInWithGoogle();
//
//                 if(user != null){
//                   Get.offAll(HomeView());
//                 }
//
//               },
//
//             )
//
//           ],
//         ),
//
//       ),
//
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'signup_view.dart';
import 'home_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  DateTime? currentBackPressTime;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final FirebaseAuth auth = FirebaseAuth.instance;
  final GoogleSignIn googleSignIn = GoogleSignIn();
  RegExp passValidRegX = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$',);

  bool loading = false;

  /// EMAIL LOGIN
  Future loginUser() async {
    if(emailController.text.isEmpty || passwordController.text.isEmpty){
      Get.snackbar("Error", "Email & Password required",
          snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,);
      return;
    }
    try {
      setState(() => loading = true);
      await auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      Get.offAll(()=> HomeView());

    } on FirebaseAuthException catch(e){
      Get.snackbar("Login Failed", e.message ?? "",
        backgroundColor: Colors.red,
        colorText: Colors.white,);
    } finally{
      setState(() => loading = false);
    }

  }

  /// GOOGLE LOGIN
  Future signInWithGoogle() async {
    try{
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if(googleUser == null) return;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await auth.signInWithCredential(credential);

      Get.offAll(()=> HomeView());

    }catch(e){
      Get.snackbar("Google Login Error", e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,);
    }

  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: onWillPop,
      child: GestureDetector(
          onTap: () => Get.focusScope?.unfocus(),
        child: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('Login',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold
                      ),),
                    SizedBox(height: 8,),
                    Text('Welcome Back',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold
                    ),),
                    SizedBox(
                        width: 150,
                        height: 150,
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: Image.asset('assets/login.png')
                        )),
                    SizedBox(height: 24),
                    TextFormField(
                      controller: emailController,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      ],
                      decoration: InputDecoration(
                        hintText: 'Email',
                        filled: true,
                        fillColor: Colors.grey.withOpacity(.1),
                        // errorText: 'Please enter you email',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: passwordController,
                      obscureText: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      ],
                      validator:  (value) {
                        if (value == null || value.isEmpty) {
                          return 'Enter your password';
                        }
                        if (!passValidRegX.hasMatch(value)) {
                          return 'Password must contain upper,lower,number & symbol';
                        }
                        if (value.length < 8) {
                          return 'Password must be 8+ characters';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: 'Password',
                        filled: true,
                        fillColor: Colors.grey.withOpacity(.1),
                        // errorText: 'Please enter you password',
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          // borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF2E7D32),
                        minimumSize: const Size(double.infinity, 44),
                      ),
                      onPressed: loading ? null : loginUser,
                      child: loading
                          ? SizedBox(
                        height: 24,
                          width: 24,
                          child: const CircularProgressIndicator(
                            color: Color(0xFF2E7D32),
                          )
                      )
                          : const Text("Login",
                      style: TextStyle(
                        color: Colors.white
                      ),),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text("Sign in with Google"),
                      onPressed: signInWithGoogle,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('You Didn\'t have account'),
                        TextButton(onPressed: ()  {
                          Get.to(() => const SignupView());
                          },
                          child:Text('Create Account',style: TextStyle(color: Get.theme.primaryColor),),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool> onWillPop() {
    final DateTime now = DateTime.now();
    if (currentBackPressTime == null || now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
      currentBackPressTime = now;
      Get.snackbar(
        'Do you Want close app',
        "Press again to exit",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return Future.value(false);
    }
    return Future.value(true);
  }
}