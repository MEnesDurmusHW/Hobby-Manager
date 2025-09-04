import 'package:flutter/cupertino.dart';

class IconOptionSection extends StatelessWidget {
  final String title;
  final String description;
  final int selectedValue;
  final List<int> options;
  final List<String>? optionLabels;
  final List<IconData>? optionIcons;
  final ValueChanged<int> onChanged;

  const IconOptionSection({
    super.key,
    required this.title,
    required this.description,
    required this.selectedValue,
    required this.options,
    this.optionLabels,
    this.optionIcons,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: CupertinoColors.systemGrey4,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 14,
                  color: CupertinoColors.systemGrey,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: options.asMap().entries.map((entry) {
                final index = entry.key;
                final option = entry.value;
                final isSelected = option == selectedValue;
                final label = optionLabels != null && optionLabels!.length > index
                    ? optionLabels![index]
                    : option.toString();
                final icon = optionIcons != null && optionIcons!.length > index
                    ? optionIcons![index]
                    : null;
                
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == options.length - 1 ? 0 : 8,
                    ),
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 12,
                      ),
                      color: isSelected 
                          ? CupertinoColors.systemBlue 
                          : CupertinoColors.systemBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      onPressed: () => onChanged(option),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (icon != null) ...[
                            Icon(
                              icon,
                              color: isSelected 
                                  ? CupertinoColors.white 
                                  : CupertinoColors.systemBlue,
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                          ],
                          Text(
                            label,
                            style: TextStyle(
                              color: isSelected 
                                  ? CupertinoColors.white 
                                  : CupertinoColors.systemBlue,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
