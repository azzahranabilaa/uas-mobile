import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../main.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final result = await AuthService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      setState(() => _isLoading = false);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: result['success'] ? Colors.green : Colors.red,
        ),
      );

      if (result['success']) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (!mounted) return;
        
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const MainScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFFF0FDF4), Color(0xFFCCFBF1)]),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Back Button
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF059669)),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text('Kembali', style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.w600)),
                  ],
                ),
              ),

              // Form
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Logo
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF14B8A6)]),
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [
                                BoxShadow(color: const Color(0xFF059669).withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
                              ],
                            ),
                            child: const Icon(Icons.person_add_rounded, size: 50, color: Colors.white),
                          ),
                          const SizedBox(height: 24),
                          const Text('Buat Akun Baru', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text('Daftar untuk memulai', style: TextStyle(color: Colors.grey[600])),
                          const SizedBox(height: 40),

                          // Name
                          _buildField(_nameController, 'Nama Lengkap', Icons.person_outline,
                            validator: (v) => v == null || v.isEmpty ? 'Nama wajib diisi' : (v.length < 3 ? 'Minimal 3 karakter' : null)),
                          const SizedBox(height: 16),

                          // Email
                          _buildField(_emailController, 'Email', Icons.email_outlined,
                            validator: (v) => v == null || v.isEmpty ? 'Email wajib diisi' : (!v.contains('@') ? 'Email tidak valid' : null)),
                          const SizedBox(height: 16),

                          // Password
                          _buildField(_passwordController, 'Password', Icons.lock_outline, isPassword: true, isVisible: _isPasswordVisible,
                            onToggle: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                            validator: (v) => v == null || v.isEmpty ? 'Password wajib diisi' : (v.length < 6 ? 'Minimal 6 karakter' : null)),
                          const SizedBox(height: 16),

                          // Confirm Password
                          _buildField(_confirmPasswordController, 'Konfirmasi Password', Icons.lock_outline, isPassword: true, isVisible: _isConfirmPasswordVisible,
                            onToggle: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                            validator: (v) => v == null || v.isEmpty ? 'Konfirmasi password wajib diisi' : (v != _passwordController.text ? 'Password tidak sama' : null)),
                          const SizedBox(height: 24),

                          // Register Button
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _register,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF059669),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Daftar Sekarang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Login Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Sudah punya akun? ', style: TextStyle(color: Colors.grey[600])),
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Masuk', style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, IconData icon,
      {bool isPassword = false, bool isVisible = false, VoidCallback? onToggle, String? Function(String?)? validator}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: TextFormField(
        controller: ctrl,
        obscureText: isPassword && !isVisible,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: const Color(0xFF059669)),
          suffixIcon: isPassword
              ? IconButton(icon: Icon(isVisible ? Icons.visibility_off : Icons.visibility), onPressed: onToggle)
              : null,
          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16)), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
        validator: validator,
      ),
    );
  }
}

