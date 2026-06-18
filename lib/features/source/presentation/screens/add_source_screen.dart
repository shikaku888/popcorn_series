import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/storage/source_storage.dart';
import '../../../series/presentation/bloc/series_bloc.dart';

class AddSourceScreen extends StatefulWidget {
  const AddSourceScreen({super.key});

  @override
  State<AddSourceScreen> createState() => _AddSourceScreenState();
}

class _AddSourceScreenState extends State<AddSourceScreen> {
  final _urlController = TextEditingController();
  final _urlFocusNode = FocusNode();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _urlController.dispose();
    _urlFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm nguồn phim'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.link, size: 48, color: AppColors.primaryRose),
            const SizedBox(height: 16),
            Text(
              'Nhập URL nguồn phim',
              style: AppTextStyles.headlineLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Dán URL chứa JSON feed series. '
              'Bạn có thể lấy từ GitHub Raw, IPFS, hoặc bất kỳ URL nào host file JSON.',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _urlController,
              focusNode: _urlFocusNode,
              decoration: InputDecoration(
                hintText: 'https://raw.githubusercontent.com/.../feed.json',
                hintStyle: AppTextStyles.bodySmall,
                prefixIcon: const Icon(Icons.link, color: AppColors.primaryRose),
                filled: true,
                fillColor: AppColors.darkCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppColors.primaryRose, width: 1.5),
                ),
                errorText: _error,
              ),
              style: AppTextStyles.bodyLarge,
              keyboardType: TextInputType.url,
              autocorrect: false,
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isLoading ? null : _addSource,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryRose,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Thêm nguồn', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Hướng dẫn:',
              style: AppTextStyles.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '1. Upload file JSON lên GitHub Raw\n'
              '2. Copy đường dẫn raw URL\n'
              '3. Dán vào ô trên và nhấn "Thêm nguồn"\n\n'
              'Định dạng JSON:\n'
              '{\n'
              '  "title": "Tên nguồn",\n'
              '  "series": [\n'
              '    {\n'
              '      "id": "series_1",\n'
              '      "title": "Tên phim",\n'
              '      "episodes": [\n'
              '        { "num": 1, "title": "Tập 1", "url": "..." }\n'
              '      ]\n'
              '    }\n'
              '  ]\n'
              '}',
              style: AppTextStyles.bodySmall.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addSource() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      setState(() => _error = 'Vui lòng nhập URL');
      return;
    }

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      setState(() => _error = 'URL phải bắt đầu bằng http:// hoặc https://');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      context.read<SourceStorage>().addSource(url);
      context.read<SeriesBloc>().add(LoadSeries(url));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đã thêm nguồn thành công!')),
        );
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      setState(() => _error = 'Không thể thêm nguồn: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
