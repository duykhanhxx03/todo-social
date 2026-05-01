import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/task.dart';
import '../../../../domain/models/user.dart' hide TimeOfDay;
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class CreateTaskScreen extends ConsumerStatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  ConsumerState<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends ConsumerState<CreateTaskScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _aliasController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  TaskType _taskType = TaskType.oneTime;
  String _category = 'health';
  DateTime _dueDate = DateTime.now().add(const Duration(hours: 1));
  TimeOfDay _dueTime = TimeOfDay.now();
  int _gracePeriod = 10;
  bool _accountabilityEnabled = false;
  VisibilityMode _visibility = VisibilityMode.selectedFriends;
  bool _countTowardStreak = true;
  bool _sensitiveFlag = false;
  final List<String> _selectedFriendIds = [];

  final _categories = [
    'health',
    'learning',
    'work',
    'reading',
    'fitness',
    'other'
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _aliasController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _dueDate = date);
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _dueTime,
    );
    if (time != null) setState(() => _dueTime = time);
  }

  void _saveTask() {
    if (!_formKey.currentState!.validate()) return;

    final dueAt = DateTime(
      _dueDate.year,
      _dueDate.month,
      _dueDate.day,
      _dueTime.hour,
      _dueTime.minute,
    );

    final task = TaskTemplate(
      id: const Uuid().v4(),
      ownerId: 'me',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      category: _category,
      type: _taskType,
      dueAt: dueAt,
      gracePeriodMinutes: _gracePeriod,
      accountabilityEnabled: _accountabilityEnabled,
      visibilityMode: _visibility,
      audienceUserIds: _selectedFriendIds,
      countTowardStreak: _countTowardStreak,
      sensitiveFlag: _sensitiveFlag,
      socialAlias: _sensitiveFlag && _aliasController.text.isNotEmpty
          ? _aliasController.text.trim()
          : null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    ref.read(tasksProvider.notifier).addTask(task);
    ref.read(occurrencesProvider.notifier).addOccurrence(
          TaskOccurrence(
            id: const Uuid().v4(),
            taskTemplateId: task.id,
            ownerId: 'me',
            scheduledForDate: DateTime.now(),
            dueAt: dueAt,
            taskTitle: task.title,
            taskCategory: task.category,
          ),
        );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final friends = ref.watch(friendsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4)),
            ),
            child: Row(
              children: [
                NeoIconButton(
                  size: 40,
                  onTap: () => context.pop(),
                  child: const Text('←',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                const Text('📝', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Tạo Task mới',
                      style: AppTheme.heading(fontSize: 22)),
                ),
                NeoButton(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  onTap: _saveTask,
                  child: Text('Lưu',
                      style: AppTheme.body(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryForeground)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  NeoTextField(
                    controller: _titleController,
                    labelText: 'Tên task *',
                    hintText: 'VD: Gym 6AM, Đọc sách 30 phút...',
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Vui lòng nhập tên task'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  NeoTextField(
                    controller: _descriptionController,
                    labelText: 'Mô tả (tùy chọn)',
                    hintText: 'Chi tiết về task...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  _NeoDropdown<String>(
                    labelText: 'Danh mục',
                    value: _category,
                    items: _categories
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(_categoryLabel(c),
                                  style: AppTheme.body(
                                      fontWeight: FontWeight.w700)),
                            ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _category = v ?? 'other'),
                  ),
                  const SizedBox(height: 16),
                  _NeoDropdown<TaskType>(
                    labelText: 'Loại task',
                    value: _taskType,
                    items: [
                      DropdownMenuItem(
                          value: TaskType.oneTime,
                          child: Text('Một lần',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w700))),
                      DropdownMenuItem(
                          value: TaskType.recurringDaily,
                          child: Text('Lặp hàng ngày',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w700))),
                      DropdownMenuItem(
                          value: TaskType.recurringWeekly,
                          child: Text('Lặp hàng tuần',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w700))),
                      DropdownMenuItem(
                          value: TaskType.recurringCustom,
                          child: Text('Tùy chỉnh',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w700))),
                    ],
                    onChanged: (v) => setState(
                        () => _taskType = v ?? TaskType.oneTime),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _selectDate,
                          child: NeoCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text('📅 Ngày',
                                    style: AppTheme.heading(
                                        fontSize: 14)),
                                const SizedBox(height: 4),
                                Text(
                                  '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
                                  style: AppTheme.body(
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: _selectTime,
                          child: NeoCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text('⏰ Giờ',
                                    style: AppTheme.heading(
                                        fontSize: 14)),
                                const SizedBox(height: 4),
                                Text(
                                  '${_dueTime.hour.toString().padLeft(2, '0')}:${_dueTime.minute.toString().padLeft(2, '0')}',
                                  style: AppTheme.body(
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _NeoDropdown<int>(
                    labelText: 'Grace period',
                    value: _gracePeriod,
                    items: const [
                      DropdownMenuItem(
                          value: 0, child: Text('Không')),
                      DropdownMenuItem(
                          value: 5, child: Text('5 phút')),
                      DropdownMenuItem(
                          value: 10, child: Text('10 phút')),
                      DropdownMenuItem(
                          value: 15, child: Text('15 phút')),
                      DropdownMenuItem(
                          value: 30, child: Text('30 phút')),
                      DropdownMenuItem(
                          value: 60, child: Text('60 phút')),
                    ],
                    onChanged: (v) =>
                        setState(() => _gracePeriod = v ?? 10),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _NeoSwitch(
                    emoji: '🔥',
                    title: 'Tính vào Streak',
                    subtitle:
                        'Task này ảnh hưởng Main Streak của bạn',
                    value: _countTowardStreak,
                    onChanged: (v) =>
                        setState(() => _countTowardStreak = v),
                  ),
                  const SizedBox(height: 12),
                  _NeoSwitch(
                    emoji: '👀',
                    title: 'Bật Accountability',
                    subtitle:
                        'Bạn bè sẽ biết khi bạn fail task này',
                    value: _accountabilityEnabled,
                    onChanged: (v) =>
                        setState(() => _accountabilityEnabled = v),
                  ),
                  if (_accountabilityEnabled) ...[
                    const SizedBox(height: 16),
                    _NeoDropdown<VisibilityMode>(
                      labelText: 'Ai sẽ thấy?',
                      value: _visibility,
                      items: [
                        DropdownMenuItem(
                          value: VisibilityMode.selectedFriends,
                          child: Text('Bạn bè được chọn',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w700)),
                        ),
                        DropdownMenuItem(
                          value: VisibilityMode.allFriends,
                          child: Text('Tất cả bạn bè',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                      onChanged: (v) => setState(() =>
                          _visibility =
                              v ?? VisibilityMode.selectedFriends),
                    ),
                    const SizedBox(height: 12),
                    if (_visibility == VisibilityMode.selectedFriends)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Chọn bạn bè',
                              style: AppTheme.heading(fontSize: 14)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: friends.map((f) {
                              final isSelected = _selectedFriendIds
                                  .contains(f.userBId);
                              return NeoChip(
                                label: f.friendDisplayName ??
                                    f.friendUsername ??
                                    '',
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.card,
                                textColor: isSelected
                                    ? AppColors.primaryForeground
                                    : AppColors.foreground,
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedFriendIds
                                          .remove(f.userBId);
                                    } else {
                                      _selectedFriendIds
                                          .add(f.userBId);
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                  ],
                  const SizedBox(height: 16),
                  _NeoSwitch(
                    emoji: '🔒',
                    title: 'Task nhạy cảm',
                    subtitle: 'Ẩn title trên lock screen và feed',
                    value: _sensitiveFlag,
                    onChanged: (v) =>
                        setState(() => _sensitiveFlag = v),
                  ),
                  if (_sensitiveFlag) ...[
                    const SizedBox(height: 8),
                    NeoTextField(
                      controller: _aliasController,
                      labelText: 'Tên thay thế cho social',
                      hintText: 'VD: Personal task',
                    ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(String cat) {
    return switch (cat) {
      'health' => '💪 Sức khỏe',
      'learning' => '📚 Học tập',
      'work' => '💼 Công việc',
      'reading' => '📖 Đọc sách',
      'fitness' => '🏃 Thể dục',
      _ => '📌 Khác',
    };
  }
}

class _NeoDropdown<T> extends StatelessWidget {
  final String labelText;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?) onChanged;

  const _NeoDropdown({
    required this.labelText,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(labelText, style: AppTheme.heading(fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.input,
            borderRadius: BorderRadius.circular(AppRadius.medium),
            border: Border.all(color: AppColors.border, width: 4),
            boxShadow: AppShadows.small(),
          ),
          child: DropdownButtonFormField<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            dropdownColor: AppColors.card,
          ),
        ),
      ],
    );
  }
}

class _NeoSwitch extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NeoSwitch({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      padding: const EdgeInsets.all(14),
      shadow: AppShadows.small(),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTheme.body(fontWeight: FontWeight.w800)),
                Text(subtitle,
                    style: AppTheme.body(
                        fontSize: 13,
                        color: AppColors.mutedForeground)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
