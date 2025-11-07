import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:nextgen_pdf_editor/nextgen_pdf_editor.dart';
import 'package:share_plus/share_plus.dart';

import '../data/local/pdf_database_helper.dart';
import '../model/pdf_model.dart';

class PdfProvider with ChangeNotifier {
  File? _selectedPdf;
  bool _isLoading = false;
  bool shouldNavigate = false;
  String? _fileName;
  String? _errorMessage;
  String? _successMessage;
  List<PdfModel> _savedPdfs = [];

  final PdfDatabaseHelper _dbHelper = PdfDatabaseHelper();

  // Public getters
  File? get selectedPdf => _selectedPdf;
  bool get isLoading => _isLoading;
  String? get fileName => _fileName;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  List<PdfModel> get savedPdfs => _savedPdfs;

  /// Sets the loading state and notifies listeners
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Clears any messages
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Sets error message
  void _setError(String message) {
    _errorMessage = message;
    _successMessage = null;
    notifyListeners();
  }

  /// Sets success message
  void _setSuccess(String message) {
    _successMessage = message;
    _errorMessage = null;
    notifyListeners();
  }

  /// Allows the user to pick a PDF file from device storage
  Future<void> pickPDF() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        _selectedPdf = File(result.files.single.path!);
        _fileName = result.files.single.name;
        _setSuccess('PDF loaded successfully!');
        shouldNavigate = true; // SET FLAG TO TRUE
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to pick PDF: $e');
    }
  }

  /// Launches the PDF editor on the selected PDF file
  Future<void> editPDF(BuildContext context) async {
    if (_selectedPdf == null) {
      _setError('No PDF selected to edit');
      return;
    }

    _setLoading(true);

    try {
      File? editedFile = await NGPdf.openEditor(context, _selectedPdf!);

      if (editedFile != null) {
        _selectedPdf = editedFile;
        _setSuccess('PDF edited successfully!');
      }
    } catch (e) {
      _setError('Error editing PDF: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Simplified savePDF method that avoids file path issues
  Future<void> savePDF() async {
    if (_selectedPdf == null) {
      _setError('No PDF to save');
      return;
    }

    if (!await _selectedPdf!.exists()) {
      _setError('PDF file not found. Please edit or select again.');
      return;
    }

    _setLoading(true);

    try {
      final fileBytes = await _selectedPdf!.readAsBytes();

      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Save PDF As',
        fileName: _fileName ?? 'edited_document.pdf',
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        bytes: fileBytes,
      );

      if (outputPath != null) {
        _setSuccess('PDF saved successfully!');
        // Also save to database
        await saveToDatabase();
      } else {
        print('Save cancelled by user');
      }
    } catch (e) {
      _setError('Error saving PDF: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Shares the PDF file to any platform (WhatsApp, Email, etc.)
  Future<void> sharePDF() async {
    if (_selectedPdf == null) {
      _setError('No PDF to share');
      return;
    }

    if (!await _selectedPdf!.exists()) {
      _setError('PDF file not found. Please edit or select again.');
      return;
    }

    try {
      final result = await Share.shareXFiles(
        [XFile(_selectedPdf!.path)],
        text: 'Sharing PDF: ${_fileName ?? "document.pdf"}',
        subject: _fileName ?? "document.pdf",
      );

      if (result.status == ShareResultStatus.success) {
        _setSuccess('PDF shared successfully!');
      } else if (result.status == ShareResultStatus.dismissed) {
        print('Share dismissed by user');
      }
    } catch (e) {
      _setError('Error sharing PDF: $e');
    }
  }

  /// Clears the selected PDF
  void clearPDF() {
    _selectedPdf = null;
    _fileName = null;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Checks if a PDF is selected
  bool get hasPdf => _selectedPdf != null;

  //!**************** DataBase Operations *******************

  /// Save current PDF to database
  Future<void> saveToDatabase() async {
    if (_selectedPdf == null) return;

    try {
      final file = _selectedPdf!;
      final stat = await file.stat();

      PdfModel pdfModel = PdfModel(
        fileName: _fileName ?? 'document.pdf',
        filePath: file.path,
        createdAt: DateTime.now(),
        fileSize: stat.size,
      );

      await _dbHelper.insertPdfFile(pdfModel);
      await _loadSavedPdfs(); // REFRESH LIST AFTER SAVING
      _setSuccess('PDF saved to library!');
    } catch (e) {
      _setError('Error saving to database: $e');
    }
  }

  /// Load PDF from database
  Future<void> loadPdfFromDatabase(PdfModel pdfModel) async {
    try {
      File file = File(pdfModel.filePath);
      if (await file.exists()) {
        _selectedPdf = file;
        _fileName = pdfModel.fileName;
        shouldNavigate = true; // SET FLAG TO TRUE FOR NAVIGATION
        _setSuccess('PDF loaded from library!');
      } else {
        _setError('PDF file not found');
      }
    } catch (e) {
      _setError('Error loading PDF: $e');
    }
  }

  /// Get all saved PDFs
  Future<List<PdfModel>> getSavedPdfs() async {
    return await _dbHelper.getAllPdfFiles();
  }

  // /// Delete PDF from database
  // Future<void> deletePdfFromDatabase(int id) async {
  //   try {
  //     shouldNavigate = false; // SET FLAG TO FALSE
  //     await _dbHelper.deletePdfFileById(id);
  //     await _loadSavedPdfs(); // REFRESH LIST AFTER DELETION
  //     _setSuccess('PDF deleted successfully!');
  //   } catch (e) {
  //     _setError('Error deleting PDF: $e');
  //   }
  // }

  /// Delete PDF from database AND storage
  Future<void> deletePdfFromDatabase(int id) async {
    try {
      // First get the PDF model to get the file path
      final pdf = _savedPdfs.firstWhere((p) => p.id == id);
      final filePath = pdf.filePath;

      // Delete from database
      await _dbHelper.deletePdfFileById(id);

      // Delete from storage
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        print('PDF deleted from storage: $filePath');
      } else {
        print('PDF file not found in storage: $filePath');
      }

      // Refresh the list
      await _loadSavedPdfs();
      _setSuccess('PDF deleted successfully!');
    } catch (e) {
      _setError('Error deleting PDF: $e');
    }
  }

  /// Load saved PDFs into memory
  Future<void> _loadSavedPdfs() async {
    _savedPdfs = await _dbHelper.getAllPdfFiles();
    notifyListeners();
  }

  /// Initialize the saved PDFs list
  Future<void> initializeSavedPdfs() async {
    await _loadSavedPdfs();
  }
}