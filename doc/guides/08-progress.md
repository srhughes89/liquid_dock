# Generic accessories with progress

Use `LiquidAccessoryPill` for a task that is not media.

![Progress accessory](../images/progress-expanded.png)


```dart
LiquidAccessoryPill(
  title: 'Uploading rehearsal',
  subtitle: '${(_progress * 100).round()}%',
  leading: const Icon(Icons.cloud_upload_outlined),
  progressIndicator: LiquidAccessoryProgress(
    value: _progress,
    label: '${(_progress * 100).round()}%',
  ),
  accessoryActions: [
    LiquidAccessoryAction(
      icon: const Icon(Icons.close),
      label: 'Cancel',
      onPressed: cancelUpload,
    ),
  ],
)
```

`progress` is the horizontal bar shorthand, a `double` from 0 to 1. `progressIndicator` adds a ring, center text, indeterminate motion, and separate visibility for Plain, expanded Liquid, and minimized Liquid. A null `value` is indeterminate.

The application owns the fraction and any label. Liquid Dock only paints the indicator.

Complete file: `example/lib/guides/progress.dart`.

Next: [Summary of active tasks](09-summary-tasks.md).
