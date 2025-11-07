import 'package:flutter/material.dart';
import '../../../viewmodel/pdf_provider.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfPreview extends StatefulWidget {
  const PdfPreview({super.key});

  @override
  State<PdfPreview> createState() => _PdfPreviewState();
}

class _PdfPreviewState extends State<PdfPreview> {
  late PdfViewerController _pdfViewerController;
  String? _currentPdfPath;

  @override
  void initState() {
    super.initState();
    _pdfViewerController = PdfViewerController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkPdfChange();
  }

  void _checkPdfChange() {
    final provider = Provider.of<PdfProvider>(context, listen: false);
    if (_currentPdfPath != provider.selectedPdf?.path) {
      _currentPdfPath = provider.selectedPdf?.path;
      _resetController();
    }
  }

  void _resetController() {
    _pdfViewerController.dispose();
    _pdfViewerController = PdfViewerController();
  }

  @override
  void dispose() {
    _pdfViewerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PdfProvider>(context);

    if (provider.selectedPdf == null) {
      return Expanded(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Center(
            child: Text('No PDF Selected'),
          ),
        ),
      );
    }

    return Expanded(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: SfPdfViewer.file(
          provider.selectedPdf!,
          key: ValueKey(provider.selectedPdf!.path),
          controller: _pdfViewerController,
          canShowPaginationDialog: true,
          pageLayoutMode: PdfPageLayoutMode.single,
          canShowScrollHead: true,
          canShowScrollStatus: true,
          onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to load PDF: ${details.description}'),
                backgroundColor: Colors.red[700],
              ),
            );
          },
        ),
      ),
    );
  }
}
