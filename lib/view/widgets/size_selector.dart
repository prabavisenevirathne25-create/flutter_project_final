import 'package:flutter/material.dart';

class SizeSelector extends StatefulWidget {
  final List<String> sizes;
  final Function(String)? onSizeSelected;
  final String? initialSize;

  const SizeSelector({
    super.key,
    this.sizes = const ['S', 'M', 'L', 'XL', 'XXL'],
    this.onSizeSelected,
    this.initialSize,
  });

  @override
  State<SizeSelector> createState() => _SizeSelectorState();
}

class _SizeSelectorState extends State<SizeSelector> {
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();

    if (widget.initialSize != null) {
      final index = widget.sizes.indexOf(widget.initialSize!);
      if (index != -1) {
        selectedIndex = index;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(widget.sizes.length, (index) {
        final isSelected = selectedIndex == index;

        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(widget.sizes[index]),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                selectedIndex = index;
              });

              widget.onSizeSelected?.call(widget.sizes[index]);
            },
            selectedColor: Theme.of(context).primaryColor,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
        );
      }),
    );
  }
}