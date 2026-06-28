import 'package:flutter/material.dart';

class Section extends StatelessWidget {
  const Section({
    required this.title,
    required this.child,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class OptionSelector<T> extends StatelessWidget {
  const OptionSelector({
    required this.value,
    required this.options,
    required this.labelFor,
    required this.onChanged,
    this.columns = 1,
    super.key,
  });

  final T value;
  final List<T> options;
  final String Function(T value) labelFor;
  final void Function(T value) onChanged;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = columns > 1 ? 8.0 : 0.0;
        final itemWidth = columns > 1
            ? (constraints.maxWidth - gap * (columns - 1)) / columns
            : constraints.maxWidth;

        return Wrap(
          spacing: gap,
          runSpacing: 8,
          children: [
            for (final option in options)
              SizedBox(
                width: itemWidth,
                child: ChoiceChip(
                  showCheckmark: false,
                  selected: option == value,
                  onSelected: (_) => onChanged(option),
                  label: Text(labelFor(option)),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: option == value
                          ? colorScheme.primary
                          : colorScheme.outlineVariant,
                    ),
                  ),
                  selectedColor: colorScheme.primaryContainer,
                  backgroundColor: colorScheme.surface,
                ),
              ),
          ],
        );
      },
    );
  }
}

class AppActionButton extends StatelessWidget {
  const AppActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.secondary = false,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    if (secondary) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      );
    }

    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.text,
    this.icon = Icons.inbox_outlined,
    super.key,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 42,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
