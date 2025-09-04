import 'package:aub_tue_wed/book_module/book_login_screen.dart';
import 'package:aub_tue_wed/book_module/book_service.dart';
import 'package:flutter/material.dart';


class BookRegisterScreen extends StatefulWidget {
  const BookRegisterScreen({super.key});

  @override
  State<BookRegisterScreen> createState() => _BookRegisterScreenState();
}

class _BookRegisterScreenState extends State<BookRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _hidePassword = true;
  String _output = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: 500),
        padding: EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildNameField(),
                SizedBox(height: 10),
                _buildEmailTextField(),
                SizedBox(height: 10),
                _buildPasswordTextField(),
                SizedBox(height: 10),
                _buildConfirmPasswordField(),
                SizedBox(height: 20),
                _buildRegisterButton(),
                SizedBox(height: 20),
                _buildOutput(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameCtrl,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.person),
        hintText: "Enter your name",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(100)),
      ),
      validator: (value) {
        if (value!.isEmpty) return "Name is required";
        return null;
      },
    );
  }

  Widget _buildEmailTextField() {
    return TextFormField(
      controller: _emailCtrl,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.email),
        hintText: "Enter email",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(100)),
      ),
      textInputAction: TextInputAction.next,
      validator: (value) {
        const pattern =
            r"(?:[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'"
            r'*+/=?^_`{|}~-]+)*|"(?:[\x01-\x08\x0b\x0c\x0e-\x1f\x21\x23-\x5b\x5d-'
            r'\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])*")@(?:(?:[a-z0-9](?:[a-z0-9-]*'
            r'[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?|\[(?:(?:(2(5[0-5]|[0-4]'
            r'[0-9])|1[0-9][0-9]|[1-9]?[0-9]))\.){3}(?:(2(5[0-5]|[0-4][0-9])|1[0-9]'
            r'[0-9]|[1-9]?[0-9])|[a-z0-9-]*[a-z0-9]:(?:[\x01-\x08\x0b\x0c\x0e-\x1f\'
            r'x21-\x5a\x53-\x7f]|\\[\x01-\x09\x0b\x0c\x0e-\x7f])+)\])';
        final regex = RegExp(pattern);

        return value!.isNotEmpty && !regex.hasMatch(value)
            ? 'Enter a valid email address'
            : null;
      },
    );
  }

  Widget _buildPasswordTextField() {
    return TextFormField(
      controller: _passCtrl,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.key),
        hintText: "Enter password",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(100)),
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _hidePassword = !_hidePassword;
            });
          },
          icon: Icon(_hidePassword ? Icons.visibility : Icons.visibility_off),
        ),
      ),
      textInputAction: TextInputAction.send,
      obscureText: _hidePassword,
      validator: (value) {
        if (value!.isEmpty) {
          return "Password is required";
        }

        if (value.length < 6) {
          return "Password is required at least 6 character";
        }

        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPassCtrl,
      obscureText: _hidePassword,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.lock),
        hintText: "Confirm password",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(100)),
      ),
      validator: (value) {
        if (value!.isEmpty) return "Confirm password is required";
        if (value != _passCtrl.text) return "Passwords do not match";
        return null;
      },
    );
  }


  Widget _buildRegisterButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            BookService.register(
              _nameCtrl.text.trim(),
              _emailCtrl.text.trim(),
              _passCtrl.text.trim(),
              _confirmPassCtrl.text.trim(),
            )
            .then((result) {
              setState(() {
                _output = "Registration successful. Please login.";
              });

              // Navigate to the login screen
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => BookLoginScreen()),
              );
            }).onError((e, s) {
              setState(() {
                _output = e.toString();
              });
            });
          }
        },
        child: Text("Register"),
      ),
    );
  }


  Widget _buildOutput() {
    return Text("Output: $_output");
  }
}