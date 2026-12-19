# Multiple active tasks

The dock has one top accessory slot. When several tasks are active, the application summarizes them in one accessory.

```dart
topAccessory: _tasks.isEmpty
    ? null
    : LiquidAccessoryPill(
        title: '${_tasks.length} tasks running',
        subtitle: _tasks.first,
        leading: const Icon(Icons.hourglass_top),
        progressIndicator: LiquidAccessoryProgress(
          value: 1 - (_tasks.length / 3),
        ),
      ),
```

Pass null to hide the slot. Do not stack several accessory pills above the dock.

The application owns the task list, ordering, and the summary text. Liquid Dock only places the widget it is given.

Complete file: `example/lib/guides/summary_tasks.dart`.

Next: [Custom accessories](10-custom-accessory.md).
