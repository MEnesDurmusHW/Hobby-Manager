import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/event_provider.dart';
import '../providers/hobby_provider.dart';
import '../models/event.dart';
import '../models/main_hobby.dart';
import '../models/sub_hobby.dart';
import '../services/navigation_service.dart';

class AddEditEventScreen extends StatefulWidget {
  final Event? event;
  final MainHobby? selectedHobby;

  const AddEditEventScreen({super.key, this.event, this.selectedHobby});

  @override
  State<AddEditEventScreen> createState() => _AddEditEventScreenState();
}

class _AddEditEventScreenState extends State<AddEditEventScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  DateTime _selectedDateTime = DateTime.now();
  MainHobby? _selectedMainHobby;
  SubHobby? _selectedSubHobby;

  bool get _isEditing => widget.event != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _populateFields();
    } else {
      _initializeForNewEvent();
    }
  }

  void _initializeForNewEvent() async {
    final hobbyProvider = Provider.of<HobbyProvider>(context, listen: false);
    await hobbyProvider.loadHobbies();
    
    // Navigator arguments'den seçili hobi kontrolü
    final selectedHobby = widget.selectedHobby;
    
    if (selectedHobby != null) {
      // Belirli bir hobi ile açıldıysa
      setState(() {
        _selectedMainHobby = selectedHobby;
        _nameController.text = _selectedMainHobby!.name;
      });
      
      // Alt hobiler var mı kontrol et
      await hobbyProvider.loadSubHobbies(_selectedMainHobby!.id!);
      if (mounted) {
        setState(() {});
      }
    } else if (hobbyProvider.hobbies.isNotEmpty) {
      // Normal açılış - ilk hobi'yi seç
      setState(() {
        _selectedMainHobby = hobbyProvider.hobbies.first;
        _nameController.text = _selectedMainHobby!.name;
      });
 
      // Alt hobiler var mı kontrol et
      await hobbyProvider.loadSubHobbies(_selectedMainHobby!.id!);
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _populateFields() async {
    final event = widget.event!;
    _nameController.text = event.name;
    _locationController.text = event.location ?? '';
    _noteController.text = event.note ?? '';
    _selectedDateTime = event.dateTime;

    // Hobi bilgilerini yükle
    if (event.mainHobbyId != null) {
      final hobbyProvider = Provider.of<HobbyProvider>(context, listen: false);
      await hobbyProvider.loadHobbies();
      _selectedMainHobby = hobbyProvider.hobbies.firstWhere(
        (hobby) => hobby.id == event.mainHobbyId,
        orElse: () => hobbyProvider.hobbies.first,
      );

      if (event.subHobbyId != null && _selectedMainHobby != null) {
        await hobbyProvider.loadSubHobbies(_selectedMainHobby!.id!);
        _selectedSubHobby = hobbyProvider.subHobbies.firstWhere(
          (subHobby) => subHobby.id == event.subHobbyId,
          orElse: () => hobbyProvider.subHobbies.first,
        );
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemGroupedBackground.resolveFrom(context),
      navigationBar: CupertinoNavigationBar(
        middle: Text(_isEditing ? 'Etkinlik Düzenle' : 'Yeni Etkinlik'),
        backgroundColor: CupertinoColors.systemBackground,
        border: const Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.5)),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('İptal'),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _saveEvent,
          child: Text(_isEditing ? 'Güncelle' : 'Kaydet'),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              decoration: BoxDecoration(
                color: CupertinoColors.systemGrey6,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Etkinlik Bilgileri',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hobi seçimi önce gelsin
                        Consumer<HobbyProvider>(
                          builder: (context, hobbyProvider, child) {
                            return Column(
                              children: [
                                // Ana Hobi Seçimi
                                GestureDetector(
                                  onTap: () => _showMainHobbyPicker(context, hobbyProvider),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: CupertinoColors.systemGrey4,
                                        width: 1,
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        const Icon(CupertinoIcons.list_bullet),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _selectedMainHobby?.name ?? 'Ana Hobi Seç',
                                            style: TextStyle(
                                              color: _selectedMainHobby != null
                                                  ? CupertinoColors.label
                                                  : CupertinoColors.placeholderText,
                                            ),
                                          ),
                                        ),
                                        const Icon(CupertinoIcons.chevron_down, size: 16),
                                      ],
                                    ),
                                  ),
                                ),
                                // Alt Hobi Seçimi (sadece alt hobi varsa göster)
                                if (_selectedMainHobby != null &&
                                    hobbyProvider.subHobbies.isNotEmpty) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(top: 12),
                                    child: GestureDetector(
                                      onTap: () => _showSubHobbyPicker(context, hobbyProvider),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: CupertinoColors.systemGrey4,
                                            width: 1,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(12),
                                        child: Row(
                                          children: [
                                            const Icon(CupertinoIcons.square_list),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _selectedSubHobby?.name ??
                                                    'Alt Hobi Seç (Opsiyonel)',
                                                style: TextStyle(
                                                  color: _selectedSubHobby != null
                                                      ? CupertinoColors.label
                                                      : CupertinoColors.placeholderText,
                                                ),
                                              ),
                                            ),
                                            const Icon(CupertinoIcons.chevron_down, size: 16),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                        // Etkinlik adı hobi seçiminden sonra gelsin
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: CupertinoTextField(
                            controller: _nameController,
                            placeholder: 'Etkinlik adı (ör. KickBox dersi, Havuz)',
                            prefix: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: const Icon(CupertinoIcons.textformat),
                            ),
                            decoration: BoxDecoration(
                              color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: CupertinoColors.systemGrey4, width: 1),
                            ),
                            padding: const EdgeInsets.all(12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: CupertinoTextField(
                            controller: _locationController,
                            placeholder: 'Mekan (opsiyonel)',
                            prefix: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: const Icon(CupertinoIcons.location),
                            ),
                            decoration: BoxDecoration(
                              color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: CupertinoColors.systemGrey4, width: 1),
                            ),
                            padding: const EdgeInsets.all(12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: CupertinoTextField(
                            controller: _noteController,
                            placeholder: 'Not (opsiyonel)',
                            prefix: Padding(
                              padding: const EdgeInsets.only(left: 8, bottom: 40),
                              child: Align(
                                alignment: Alignment.topLeft,
                                child: const Icon(CupertinoIcons.doc_text),
                              ),
                            ),
                            maxLines: 3,
                            decoration: BoxDecoration(
                              color: CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: CupertinoColors.systemGrey4, width: 1),
                            ),
                            padding: const EdgeInsets.all(12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGrey6,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tarih ve Saat',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Container(
                        decoration: BoxDecoration(
                          color: CupertinoColors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: CupertinoColors.systemGrey4, width: 1),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  Icon(CupertinoIcons.calendar, color: CupertinoColors.systemGrey),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: Expanded(
                                      child: Text(
                                        _formatDateTime(_selectedDateTime),
                                        style: const TextStyle(fontSize: 16),
                                      ),
                                    ),
                                  ),
                                  Spacer(),
                                  CupertinoButton(
                                    padding: EdgeInsets.zero,
                                    onPressed: _showDateTimePicker,
                                    child: const Text('Değiştir'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Container(
                decoration: BoxDecoration(
                  color: CupertinoColors.systemGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: CupertinoColors.systemGreen.withOpacity(0.3), width: 1),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          CupertinoIcons.info_circle,
                          color: CupertinoColors.systemGreen,
                          size: 20,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: const Text(
                            'Etkinlik Türü',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: CupertinoColors.systemGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: const Text(
                        'Etkinlikler zamanı sabit olan hobilerdir. Takvim görünümünde özel olarak gösterilir ve stack sıralamasına dahil edilmez.',
                        style: TextStyle(fontSize: 14, color: CupertinoColors.systemGreen),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} - '
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';
  }

  void _showDateTimePicker() {
    NavigationService.showPickerModal(
      context: context,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CupertinoButton(
                  child: const Text('İptal'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                CupertinoButton(
                  child: const Text('Seç'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {});
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.dateAndTime,
              initialDateTime: _selectedDateTime,
              minimumDate: DateTime.now().subtract(const Duration(days: 1)),
              onDateTimeChanged: (DateTime newDateTime) {
                setState(() {
                  _selectedDateTime = newDateTime;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  void _saveEvent() async {
    // Validation
    if (_nameController.text.trim().isEmpty) {
      _showErrorDialog('Etkinlik adı boş olamaz');
      return;
    }

    try {
      final event = Event(
        id: _isEditing ? widget.event!.id : null,
        name: _nameController.text.trim(),
        dateTime: _selectedDateTime,
        location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        mainHobbyId: _selectedMainHobby?.id,
        subHobbyId: _selectedSubHobby?.id,
        isCompleted: _isEditing ? widget.event!.isCompleted : false,
      );

      final eventProvider = Provider.of<EventProvider>(context, listen: false);

      if (_isEditing) {
        await eventProvider.updateEvent(event);
      } else {
        await eventProvider.addEvent(event);
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      _showErrorDialog('Etkinlik kaydedilirken hata oluştu');
    }
  }

  void _showMainHobbyPicker(BuildContext context, HobbyProvider hobbyProvider) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: CupertinoColors.systemBackground,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: CupertinoColors.systemBackground,
                border: Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('İptal'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    child: const Text('Seç'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                itemExtent: 40,
                scrollController: FixedExtentScrollController(
                  initialItem: _selectedMainHobby != null
                      ? hobbyProvider.hobbies.indexOf(_selectedMainHobby!)
                      : 0,
                ),
                onSelectedItemChanged: (index) {
                  _selectMainHobby(hobbyProvider.hobbies[index], hobbyProvider);
                },
                children: hobbyProvider.hobbies
                    .map((hobby) => Center(child: Text(hobby.name)))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectMainHobby(MainHobby hobby, HobbyProvider hobbyProvider) async {
    setState(() {
      _selectedMainHobby = hobby;
      _selectedSubHobby = null; // Alt hobi seçimini sıfırla

      // Event adını otomatik güncelle (sadece boşsa veya önceki hobi adıyla aynıysa)
      if (_nameController.text.isEmpty ||
          hobbyProvider.hobbies.any((h) => h.name == _nameController.text)) {
        _nameController.text = hobby.name;
      }
    });

    // Alt hobiler var mı kontrol et
    await hobbyProvider.loadSubHobbies(hobby.id!);
    if (mounted) {
      setState(() {});
    }
  }

  void _showSubHobbyPicker(BuildContext context, HobbyProvider hobbyProvider) async {
    if (_selectedMainHobby == null) return;

    await hobbyProvider.loadSubHobbies(_selectedMainHobby!.id!);

    if (!mounted) return;

    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: CupertinoColors.systemBackground,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: CupertinoColors.systemBackground,
                border: Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('İptal'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    child: const Text('Seç'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                itemExtent: 40,
                scrollController: FixedExtentScrollController(
                  initialItem: _selectedSubHobby != null
                      ? hobbyProvider.subHobbies.indexOf(_selectedSubHobby!) + 1
                      : 0,
                ),
                onSelectedItemChanged: (index) {
                  if (index == 0) {
                    setState(() {
                      _selectedSubHobby = null;
                    });
                  } else {
                    setState(() {
                      _selectedSubHobby = hobbyProvider.subHobbies[index - 1];
                    });
                  }
                },
                children: [
                  const Center(child: Text('Alt hobi yok')),
                  ...hobbyProvider.subHobbies
                      .map((subHobby) => Center(child: Text(subHobby.name)))
                      .toList(),
                ],
              ),
            ),
          ],
        ),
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
