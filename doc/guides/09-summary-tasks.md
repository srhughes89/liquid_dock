# Multiple active tasks

![Multiple active tasks](../images/tasks-expanded.png)

The dock has one top accessory slot. When several tasks are active, the application summarizes them in one accessory.

Use a count and a status line. Do not invent an aggregate completion percentage from the number of remaining tasks.

```dart
topAccessory: _tasks.isEmpty
    ? null
    : LiquidAccessoryPill(
        title: '${_tasks.length} tasks running',
        subtitle: 'Next: ${_tasks.first}',
        leading: const Icon(Icons.hourglass_top),
      ),
```

Pass null to hide the slot. Do not stack several accessory pills above the dock.

If one task has a real progress value, show that task's own indicator. A summary of several tasks should stay a count and a status, unless the application has a measured combined value.

The application owns the task list, ordering, and the summary text. Liquid Dock only places the widget it is given.

Complete file: `example/lib/guides/summary_tasks.dart`.

Next: [Custom accessories](10-custom-accessory.md).
