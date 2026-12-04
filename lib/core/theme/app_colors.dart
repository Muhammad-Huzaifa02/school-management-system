import 'package:flutter/material.dart';

/// Central color definitions for the Liquid Glass design system.
/// Tailored for Govt. Central Model School, Lahore (School ERP + LMS).
class AppColors {
  // Brand & Accent Colors
  static const Color primary = Color(0xFF1E3A8A); // Royal Navy
  static const Color primaryLight = Color(0xFF3B82F6); // Vibrant Blue
  static const Color primaryDark = Color(0xFF0F172A); // Slate 900
  static const Color secondary = Color(0xFF0D9488); // Deep Teal
  static const Color accent = Color(0xFF6366F1); // Indigo Accent

  // Status & Role Accents
  static const Color success = Color(0xFF10B981); // Emerald
  static const Color warning = Color(0xFFF59E0B); // Amber
  static const Color error = Color(0xFFEF4444); // Crimson
  static const Color info = Color(0xFF0284C7); // Sky Blue

  // Light Mode Glass Palette
  static const Color lightBackground = Color(0xFFF1F5F9); // Crisp Slate 100
  static const Color lightGlassSurface = Color(0xCCFFFFFF); // 80% opacity white
  static const Color lightGlassSurfaceHover = Color(0xE6FFFFFF); // 90% opacity white
  static const Color lightGlassBorder = Color(0x40CBD5E1); // Subtle border
  static const Color lightGlassBorderHighlight = Color(0x80FFFFFF); // Light specular rim
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  // Dark Mode Glass Palette
  static const Color darkBackground = Color(0xFF090D16); // Deep Obsidian
  static const Color darkGlassSurface = Color(0xB31E293B); // 70% opacity slate
  static const Color darkGlassSurfaceHover = Color(0xCC334155); // 80% opacity slate
  static const Color darkGlassBorder = Color(0x33475569); // Subtle dark border
  static const Color darkGlassBorderHighlight = Color(0x2694A3B8); // Glass sheen
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Portal-specific Badge Colors
  static const Color ownerBadge = Color(0xFF8B5CF6);
  static const Color principalBadge = Color(0xFF2563EB);
  static const Color vicePrincipalBadge = Color(0xFF0284C7);
  static const Color teacherBadge = Color(0xFF10B981);
  static const Color accountantBadge = Color(0xFFF59E0B);
  static const Color admissionsBadge = Color(0xFFEC4899);
  static const Color examControllerBadge = Color(0xFF6366F1);
  static const Color librarianBadge = Color(0xFF14B8A6);
  static const Color transportBadge = Color(0xFFF97316);
}
