part of 'quiz_page.dart';

/// Bottom sheet coretan yang mengelola & men-dispose [TextEditingController]
/// secara aman bersama lifecycle widget sheet.
class _ScratchSheet extends StatefulWidget {
  const _ScratchSheet({
    required this.questionNumber,
    required this.initialText,
  });

  final int questionNumber;
  final String initialText;

  @override
  State<_ScratchSheet> createState() => _ScratchSheetState();
}

class _ScratchSheetState extends State<_ScratchSheet> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.initialText);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSizes.spaceXl,
          0,
          AppSizes.spaceXl,
          MediaQuery.of(context).viewInsets.bottom + AppSizes.spaceXl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Coretan Soal ${widget.questionNumber}',
              style: AppTextStyles.titleMd,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            TextField(
              controller: _ctrl,
              autofocus: true,
              maxLines: 6,
              minLines: 4,
              style: AppTextStyles.mathInline,
              decoration: const InputDecoration(
                hintText: 'Tulis langkah pengerjaanmu di sini...',
              ),
            ),
            const SizedBox(height: AppSizes.spaceMd),
            NeoButton(
              expand: true,
              color: AppColors.accentYellow,
              icon: Icons.check_rounded,
              label: 'Simpan',
              onPressed: () => Navigator.pop<String>(context, _ctrl.text),
            ),
          ],
        ),
      ),
    );
  }
}
