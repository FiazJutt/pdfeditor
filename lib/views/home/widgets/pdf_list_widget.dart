import 'package:flutter/material.dart';
import '../../../views/home/widgets/welcome_section.dart';
import 'package:provider/provider.dart';
import '../../../model/pdf_model.dart';
import '../../../viewmodel/pdf_provider.dart';

class PdfLibraryWidget extends StatefulWidget {
  const PdfLibraryWidget({super.key});

  @override
  State<PdfLibraryWidget> createState() => _PdfLibraryWidgetState();
}

class _PdfLibraryWidgetState extends State<PdfLibraryWidget> {
  @override
  void initState() {
    super.initState();
    // Initialize saved PDFs when widget loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PdfProvider>().initializeSavedPdfs();
    });
  }

  // ✅ ADD THIS METHOD FOR REFRESH
  Future<void> _loadSavedPdfs() async {
    await context.read<PdfProvider>().initializeSavedPdfs();
  }

  void _loadPdf(PdfModel pdf) {
    context.read<PdfProvider>().loadPdfFromDatabase(pdf);
  }

  void _deletePdf(PdfModel pdf) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        title: const Text('Delete PDF'),
        content: Text('Delete "${pdf.fileName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // Add small delay to prevent tap propagation
              await Future.delayed(const Duration(milliseconds: 100));
              if (mounted) {
                context.read<PdfProvider>().deletePdfFromDatabase(pdf.id!);
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedPdfs = context.watch<PdfProvider>().savedPdfs;

    return savedPdfs.isEmpty ? _buildEmptyState() : _buildPdfList(savedPdfs);
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No PDFs Found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPdfList(List<PdfModel> savedPdfs) {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 16, 12),
          child: Column(
            children: [
              // Simple Welcome Section
              const WelcomeSection(),
            ],
          ),
        ),

        // PDF List
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: savedPdfs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final pdf = savedPdfs[index];
              return _PdfListItem(
                pdf: pdf,
                onTap: () => _loadPdf(pdf),
                onDelete: () => _deletePdf(pdf),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PdfListItem extends StatelessWidget {
  final PdfModel pdf;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PdfListItem({
    required this.pdf,
    required this.onTap,
    required this.onDelete,
  });

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays}d ago';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.red[400]!, Colors.red[600]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.picture_as_pdf, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pdf.fileName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          _formatFileSize(pdf.fileSize),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(pdf.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Stop propagation by handling tap here
                  onDelete();
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(Icons.delete_outline, color: Colors.grey[500], size: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}