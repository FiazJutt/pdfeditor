import 'package:flutter/material.dart';
import '../../../viewmodel/pdf_provider.dart';
import 'package:provider/provider.dart';
import 'action_button.dart';

class ActionsSection extends StatelessWidget {
  const ActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PdfProvider>(context);

    return Card(
      elevation: 1,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: ActionButton(
                icon: Icons.edit_rounded,
                label: 'Edit',
                onPressed: () => provider.editPDF(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ActionButton(
                icon: Icons.save_rounded,
                label: 'Save',
                onPressed: provider.savePDF,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ActionButton(
                icon: Icons.share_rounded,
                label: 'Share',
                onPressed: provider.sharePDF,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
