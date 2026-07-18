import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double elevation;
  final Color? shadowColor;
  final Border? border;

  const CustomCard({
    Key? key,
    required this.child,
    this.onTap,
    this.color,
    this.gradient,
    this.borderRadius = 24.0,
    this.padding,
    this.margin,
    this.elevation = 4.0,
    this.shadowColor,
    this.border,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ?? Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
        boxShadow: elevation > 0
            ? [
                BoxShadow(
                  color: shadowColor ?? const Color(0xFF0F172A).withOpacity(0.04),
                  blurRadius: elevation * 4,
                  offset: Offset(0, elevation * 1.5),
                  spreadRadius: -1,
                ),
                BoxShadow(
                  color: shadowColor ?? const Color(0xFF0F172A).withOpacity(0.02),
                  blurRadius: elevation,
                  offset: Offset(0, elevation * 0.5),
                  spreadRadius: -1,
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: const Color(0xFF2563EB).withOpacity(0.04),
          highlightColor: const Color(0xFF2563EB).withOpacity(0.02),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(20.0),
            child: child,
          ),
        ),
      ),
    );
  }
}
