import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/hobby_provider.dart';
import '../models/main_hobby.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/option_section.dart';
import '../widgets/icon_option_section.dart';
import '../widgets/section_container.dart';
import '../widgets/info_section.dart';

class AddEditHobbyScreen extends StatefulWidget {
  final MainHobby? hobby;

  const AddEditHobbyScreen({super.key, this.hobby});

  @override
  State<AddEditHobbyScreen> createState() => _AddEditHobbyScreenState();
}

class _AddEditHobbyScreenState extends State<AddEditHobbyScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _targetRepeatController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();

  double _importance = 1.0;
  int _repeatImportance = 1;
  int _energy = 1;

  bool get _isEditing => widget.hobby != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _populateFields();
    }
  }

  void _populateFields() {
    final hobby = widget.hobby!;
    _nameController.text = hobby.name;
    _durationController.text = hobby.duration.toString();
    _targetRepeatController.text = hobby.targetRepeat.toString();
    _locationController.text = hobby.location ?? '';
    _importance = hobby.importance;
    _repeatImportance = hobby.repeatImportance;
    _energy = hobby.energy;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _targetRepeatController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        middle: Text(_isEditing ? 'Hobi Düzenle' : 'Yeni Hobi'),
        backgroundColor: CupertinoColors.systemBackground,
        border: const Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.5)),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('İptal'),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _saveHobby,
          child: Text(_isEditing ? 'Güncelle' : 'Kaydet'),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SectionContainer(
              title: 'Temel Bilgiler',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    controller: _nameController,
                    placeholder: 'Hobi adı (ör. Spor, Kitap, Müzik)',
                    icon: CupertinoIcons.textformat,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: CustomTextField(
                      controller: _durationController,
                      placeholder: 'Süre (dakika)',
                      icon: CupertinoIcons.clock,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: CustomTextField(
                      controller: _locationController,
                      placeholder: 'Mekan (opsiyonel)',
                      icon: CupertinoIcons.location,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SectionContainer(
                title: 'Hedef ve Önemler',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextField(
                      controller: _targetRepeatController,
                      placeholder: 'Haftalık hedef tekrar',
                      icon: CupertinoIcons.repeat,
                      keyboardType: TextInputType.number,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: OptionSection(
                        title: 'Önem',
                        description: 'Hobinin genel önemi (1-5)',
                        selectedValue: _importance.toInt(),
                        options: const [1, 2, 3, 4, 5],
                        onChanged: (value) => setState(() => _importance = value.toDouble()),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: OptionSection(
                        title: 'Tekrar Önemi',
                        description: 'Tekrarlar arttıkça puan düşüş hızı (1-3)',
                        selectedValue: _repeatImportance,
                        options: const [1, 2, 3],
                        optionLabels: const ['Düşük', 'Orta', 'Yüksek'],
                        onChanged: (value) => setState(() => _repeatImportance = value),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: IconOptionSection(
                        title: 'Konsantrasyon',
                        description: 'Bu hobi ne kadar zihinsel odak gerektirir?',
                        selectedValue: _energy,
                        options: const [1, 2, 3],
                        optionLabels: const ['Rahatım', 'Dikkat', 'Tam Odak'],
                        optionIcons: const [
                          CupertinoIcons.circle,
                          CupertinoIcons.circle_fill,
                          CupertinoIcons.scope,
                        ],
                        onChanged: (value) => setState(() => _energy = value),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: InfoSection(
                title: 'Stack Algoritması',
                content:
                    'Tekrar Önemi puan düşüş hızını belirler:\n'
                    '• 3: Her tekrar 0.5 puan düşer\n'
                    '• 2: Her tekrar 1 puan düşer\n'
                    '• 1: Her tekrar 1.5 puan düşer',
                icon: CupertinoIcons.info_circle,
              ),
            ),
            if (_isEditing) ...[
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: CupertinoButton(
                  onPressed: _deleteHobby,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(CupertinoIcons.delete, color: CupertinoColors.white, size: 18),
                      Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Text('Hobi Sil', style: TextStyle(color: CupertinoColors.systemRed)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _saveHobby() async {
    // Validation
    if (_nameController.text.trim().isEmpty) {
      _showErrorDialog('Hobi adı boş olamaz');
      return;
    }

    final duration = int.tryParse(_durationController.text);
    if (duration == null || duration <= 0) {
      _showErrorDialog('Geçerli bir süre girin');
      return;
    }

    final targetRepeat = int.tryParse(_targetRepeatController.text);
    if (targetRepeat == null || targetRepeat <= 0) {
      _showErrorDialog('Geçerli bir haftalık hedef girin');
      return;
    }

    try {
      final hobby = MainHobby(
        id: _isEditing ? widget.hobby!.id : null,
        name: _nameController.text.trim(),
        duration: duration,
        importance: _importance,
        targetRepeat: targetRepeat,
        repeatImportance: _repeatImportance,
        location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
        energy: _energy,
      );

      final hobbyProvider = Provider.of<HobbyProvider>(context, listen: false);

      if (_isEditing) {
        await hobbyProvider.updateHobby(hobby);
      } else {
        await hobbyProvider.addHobby(hobby);
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showErrorDialog('Hobi kaydedilirken hata oluştu');
    }
  }

  void _deleteHobby() {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Hobi Sil'),
        content: const Text('Bu hobi ve tüm etkinlikleri silinecek. Bu işlem geri alınamaz.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('İptal'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.of(context).pop(); // Close dialog

              try {
                final hobbyProvider = Provider.of<HobbyProvider>(context, listen: false);
                await hobbyProvider.deleteHobby(widget.hobby!.id!);

                if (mounted) {
                  Navigator.of(context).pop(); // Go back to hobbies list
                }
              } catch (e) {
                _showErrorDialog('Hobi silinirken hata oluştu');
              }
            },
            child: const Text('Sil'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Hata'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('Tamam'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
