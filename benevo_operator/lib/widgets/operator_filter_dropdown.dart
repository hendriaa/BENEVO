import 'package:flutter/material.dart';
import '../config/app_colors.dart';

class OperatorFilterDropdown extends StatelessWidget {
  final String placeholder;
  final String? selectedValue;
  final List<String> options;
  final ValueChanged<String?> onSelected;
  final double menuWidth;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final bool expandContent;

  const OperatorFilterDropdown({
    super.key,
    required this.placeholder,
    required this.selectedValue,
    required this.options,
    required this.onSelected,
    this.menuWidth = 175,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    this.fontSize = 11.5,
    this.expandContent = false,
  });

  Future<void> _openMenu(BuildContext context) async {
    final RenderBox button = context.findRenderObject()! as RenderBox;
    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;

    final Offset topLeft =
        button.localToGlobal(Offset.zero, ancestor: overlay);
    final RelativeRect position = RelativeRect.fromLTRB(
      topLeft.dx,
      topLeft.dy + button.size.height + 4,
      overlay.size.width - (topLeft.dx + menuWidth),
      0,
    );

    final List<PopupMenuEntry<String>> entries = [];
    for (int i = 0; i < options.length; i++) {
      final option = options[i];
      final isSelected = selectedValue == option;
      entries.add(
        PopupMenuItem<String>(
          value: option,
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: SizedBox(
            width: menuWidth - 24,
            child: Text(
              option,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color:
                    isSelected ? AppColors.primaryIndigo : AppColors.textPrimary,
              ),
            ),
          ),
        ),
      );
      if (i < options.length - 1) {
        entries.add(const PopupMenuDivider(height: 1));
      }
    }

    final result = await showMenu<String>(
      context: context,
      position: position,
      color: AppColors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE6E2EF), width: 1),
      ),
      constraints: BoxConstraints(
        minWidth: menuWidth,
        maxWidth: menuWidth,
        maxHeight: 330,
      ),
      items: entries,
    );

    if (result != null) {
      if (result == selectedValue) {
        onSelected(null);
      } else {
        onSelected(result);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayText = selectedValue ?? placeholder;

    return Builder(
      builder: (innerContext) {
        return InkWell(
          onTap: () => _openMenu(innerContext),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: const Color(0xFFE2DFEC),
                width: 1,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x124A359F),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: expandContent ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: expandContent
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.start,
              children: [
                Flexible(
                  child: Text(
                    displayText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w500,
                      color: selectedValue != null
                          ? AppColors.primaryIndigo
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.arrow_drop_down_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
