import 'package:flutter/material.dart';

const Color kBackground = Color(0xFF1E1E1E);
const Color kFieldBg = Color(0xFF2B2B2B);
const Color kHintColor = Color(0xFFA0A0A0);
const double kRadius = 14.0;

const Gradient kPrimaryGradient = LinearGradient(
  colors: [Color(0xFFA259FF), Color(0xFFFA87FD)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Rounded input with animated focus/hover visuals.
class AnimatedInput extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final bool obscure;
  final Widget? suffix;
  final TextInputType keyboardType;

  const AnimatedInput({
    required this.controller,
    required this.focusNode,
    required this.hint,
    this.obscure = false,
    this.suffix,
    this.keyboardType = TextInputType.text,
    super.key,
  });

  @override
  State<AnimatedInput> createState() => _AnimatedInputState();
}

class _AnimatedInputState extends State<AnimatedInput> {
  bool _hover = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final bool focused = widget.focusNode.hasFocus;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: kFieldBg,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(
            color: focused
                ? Colors.deepPurple.withOpacity(0.9)
                : Colors.grey.withOpacity(0.18),
            width: focused ? 1.0 : 0.6,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_hover ? 0.35 : 0.25),
              blurRadius: _hover ? 12 : 8,
              offset: const Offset(0, 6),
            ),
            if (focused)
              BoxShadow(
                color: Colors.deepPurple.withOpacity(0.12),
                blurRadius: 18,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                keyboardType: widget.keyboardType,
                obscureText: widget.obscure,
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: widget.hint,
                  hintStyle: const TextStyle(color: kHintColor),
                ),
              ),
            ),
            if (widget.suffix != null) widget.suffix!,
          ],
        ),
      ),
    );
  }
}

// Gradient rounded button.
class GradientButton extends StatelessWidget {
  final VoidCallback onTap;
  final String label;
  final double height;
  const GradientButton({
    required this.onTap,
    required this.label,
    this.height = 52,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: kPrimaryGradient,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          height: height,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
