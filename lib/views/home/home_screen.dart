import 'package:flutter/material.dart';
import '../../views/home/widgets/pdf_list_widget.dart';
import '../../views/pdfviewer/pdf_viewer.dart';
import '../../views/settings/settings_screen.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/pdf_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    _setupProviderListener();
  }

  void _setupProviderListener() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<PdfProvider>();
      provider.addListener(_handleProviderChanges);
    });
  }

  void _handleProviderChanges() {
    if (!mounted) return;

    final provider = context.read<PdfProvider>();

    // ONLY navigate when shouldNavigate flag is true
    if (provider.hasPdf &&
        provider.shouldNavigate &&
        ModalRoute.of(context)?.isCurrent == true) {
      provider.shouldNavigate = false; // Reset flag to prevent repeated navigation
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PdfViewerScreen()),
      );
    }

    // Handle messages
    if (provider.errorMessage != null) {
      _showSnackBar(provider.errorMessage!, isError: true);
      provider.clearMessages();
    } else if (provider.successMessage != null) {
      _showSnackBar(provider.successMessage!);
      provider.clearMessages();
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height - 150, right: 20, left: 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'PDF Editor',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],

      ),
      body: const PdfLibraryWidget(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.read<PdfProvider>().pickPDF(),
        backgroundColor: Colors.black,
        // backgroundColor: Colors.grey[850],
        // backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}