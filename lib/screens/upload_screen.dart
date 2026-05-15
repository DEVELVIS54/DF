// lib/screens/upload_screen.dart
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../config/constants.dart';
import '../services/api_service.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  String? _filePath;
  String? _fileName;
  bool _loading = false;
  String? _result;
  String? _error;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _filePath = result.files.single.path;
        _fileName = result.files.single.name;
        _result = null;
        _error = null;
      });
    }
  }

  Future<void> _analyse() async {
    if (_filePath == null) return;
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
    });
    try {
      final api = context.read<ApiService>();
      final data = await api.postMultipart(
        '/documents/upload/',
        _filePath!,
        'fichier',
      );
      setState(() {
        _result = data['resultat_analyse'] as String? ??
            'Document analysé avec succès.';
      });
    } catch (e) {
      setState(() => _error = 'Erreur lors de l\'analyse du document.');
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('Analyser un document')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: _pickFile,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.or,
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
                  borderRadius:
                  BorderRadius.circular(AppDimensions.radiusMedium),
                  color: AppColors.orTransparent,
                ),
                child: Column(
                  children: [
                    const Icon(Icons.picture_as_pdf,
                        color: AppColors.or, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      _fileName ?? 'Appuyez pour sélectionner un PDF',
                      style: TextStyle(
                        color: _fileName != null ? AppColors.or : Colors.grey,
                        fontWeight: _fileName != null
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (_filePath == null || _loading) ? null : _analyse,
              child: _loading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.or),
              )
                  : const Text('ANALYSER LE DOCUMENT'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!,
                  style: const TextStyle(color: AppColors.rouge, fontSize: 13)),
            ],
            if (_result != null) ...[
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.paddingMedium),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.grisDark : AppColors.grisClair,
                  border: Border.all(color: AppColors.or.withValues(alpha: 0.4)),
                  borderRadius:
                  BorderRadius.circular(AppDimensions.radiusMedium),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Résultat de l\'analyse',
                      style: TextStyle(
                        color: AppColors.or,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(_result!, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 16),
                    const Text(
                      '⚠ Cette analyse est générée par IA et ne constitue pas un avis juridique professionnel.',
                      style: TextStyle(
                        color: AppColors.or,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}