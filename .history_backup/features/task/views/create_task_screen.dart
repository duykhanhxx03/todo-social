import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/task.dart';
import '../../../../domain/models/user.dart';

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

  final _categories = ['health', 'learning', 'work', 'reading', 'fitness', 'other'];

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

    // Also create today's occurrence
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
    final colorScheme = Theme.of(context).colorScheme;
    final friends = ref.watch(friendsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo Task mới'),
        actions: [
          TextButton(
            onPressed: _saveTask,
            child: const Text('Lưu'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Tên task *',
                hintText: 'VD: Gym 6AM, Đọc sách 30 phút...',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Vui lòng nhập tên task' : null,
            ),
            const SizedBox(height: 16),

            // Description
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Mô tả (tùy chọn)',
                hintText: 'Chi tiết về task...',
              ),
            ),
            const SizedBox(height: 16),

            // Category
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Danh mục'),
              items: _categories
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(_categoryLabel(c)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? 'other'),
            ),
            const SizedBox(height: 16),

            // Task type
            DropdownButtonFormField<TaskType>(
              value: _taskType,
              decoration: const InputDecoration(labelText: 'Loại task'),
              items: const [
                DropdownMenuItem(value: TaskType.oneTime, child: Text('Một lần')),
                DropdownMenuItem(
                    value: TaskType.recurringDaily, child: Text('Lặp hàng ngày')),
                DropdownMenuItem(
                    value: TaskType.recurringWeekly, child: Text('Lặp hàng tuần')),
                DropdownMenuItem(
                    value: TaskType.recurringCustom, child: Text('Tùy chỉnh')),
              ],
              onChanged: (v) => setState(() => _taskType = v ?? TaskType.oneTime),
            ),
            const SizedBox(height: 16),

            // Due date & time
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _selectDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Ngày',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        '${_dueDate.day}/${_dueDate.month}/${_dueDate.year}',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: _selectTime,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Giờ',
                        prefixIcon: Icon(Icons.access_time),
                      ),
                      child: Text(
                        '${_dueTime.hour.toString().padLeft(2, '0')}:${_dueTime.minute.toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Grace period
            DropdownButtonFormField<int>(
              value: _gracePeriod,
              decoration: const InputDecoration(
                labelText: 'Grace period',
                helperText: 'Thời gian gia hạn sau deadline',
              ),
              items: const [
                DropdownMenuItem(value: 0, child: Text('Không')),
                DropdownMenuItem(value: 5, child: Text('5 phút')),
                DropdownMenuItem(value: 10, child: Text('10 phút')),
                DropdownMenuItem(value: 15, child: Text('15 phút')),
                DropdownMenuItem(value: 30, child: Text('30 phút')),
                DropdownMenuItem(value: 60, child: Text('60 phút')),
              ],
              onChanged: (v) => setState(() => _gracePeriod = v ?? 10),
            ),
            const SizedBox(height: 24),

            // Divider
            const Divider(),
            const SizedBox(height: 16),

            // Streak
            SwitchListTile(
              title: const Text('Tính vào Streak'),
              subtitle: const Text('Task này ảnh hưởng Main Streak của bạn'),
              value: _countTowardStreak,
              onChanged: (v) => setState(() => _countTowardStreak = v),
            ),

            // Accountability
            SwitchListTile(
              title: const Text('Bật Accountability'),
              subtitle: const Text('Bạn bè sẽ biết khi bạn fail task này'),
              value: _accountabilityEnabled,
              onChanged: (v) => setState(() => _accountabilityEnabled = v),
            ),

            if (_accountabilityEnabled) ...[
              const SizedBox(height: 16),
              // Visibility
              DropdownButtonFormField<VisibilityMode>(
                value: _visibility,
                decoration: const InputDecoration(labelText: 'Ai sẽ thấy?'),
                items: const [
                  DropdownMenuItem(
                    value: VisibilityMode.selectedFriends,
                    child: Text('Bạn bè được chọn'),
                  ),
                  DropdownMenuItem(
                    value: VisibilityMode.allFriends,
                    child: Text('Tất cả bạn bè'),
                  ),
                ],
                onChanged: (v) =>
                    setState(() => _visibility = v ?? VisibilityMode.selectedFriends),
              ),
              const SizedBox(height: 12),

              if (_visibility == VisibilityMode.selectedFriends)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chọn bạn bè',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: friends.map((f) {
                        final isSelected =
                            _selectedFriendIds.contains(f.userBId);
                        return FilterChip(
                          label: Text(f.friendDisplayName ?? f.friendUsername ?? ''),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedFriendIds.add(f.userBId);
                              } else {
                                _selectedFriendIds.remove(f.userBId);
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

            // Sensitive
            SwitchListTile(
              title: const Text('Task nhạy cảm'),
              subtitle: const Text('Ẩn title trên lock screen và feed'),
              value: _sensitiveFlag,
              onChanged: (v) => setState(() => _sensitiveFlag = v),
            ),

            if (_sensitiveFlag) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: _aliasController,
                decoration: const InputDecoration(
                  labelText: 'Tên thay thế cho social',
                  hintText: 'VD: Personal task',
                ),
              ),
            ],

            const SizedBox(height: 80),
          ],
        ),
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
