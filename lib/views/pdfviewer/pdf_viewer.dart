import 'package:flutter/material.dart';
import '../../views/pdfviewer/widgets/actions_section.dart';
import '../../views/pdfviewer/widgets/pdf_info_card.dart';
import '../../views/pdfviewer/widgets/pdf_preview.dart';
import 'package:provider/provider.dart';
import '../../viewmodel/pdf_provider.dart';

class PdfViewerScreen extends StatelessWidget {
  const PdfViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('PDF Viewer'),
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Pick another PDF button
          Consumer<PdfProvider>(
            builder: (context, provider, child) {
              return IconButton(
                onPressed: provider.pickPDF,
                icon: const Icon(Icons.upload_file),
                tooltip: 'Pick another PDF',
              );
            },
          ),
        ],
      ),
      body: Consumer<PdfProvider>(
        builder: (context, provider, child) {
          // Show PDF content
          return Column(
            children: [
              const SizedBox(height: 16),

              // File info card
              const PdfInfoCard(),
              const SizedBox(height: 12),

              // PDF Preview
              PdfPreview(),

              // Action buttons
              const ActionsSection(),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }
}