# em-sea Style Guide

Last Updated: 2026-12-02

## 1. Principles

- **DRY:** Pull complex duplicate logic (loops, regex, complicated bits) into reusable functions.
- **Single Responsibility:** Keep each function focused on one task.
- **Plain Math:** Keep calculations easy to read by combining repeated variables and using clear functions (sin, cos) instead of long decimals or complex shortcuts.
- **Handle Errors:** Catch or bubble up internal errors while allowing users to make ridiculous configurations.
- **Tidy:** Comment out unused variables during testing and delete them later.
- **Preview:** Use $preview to generate planning layouts when shapes interact and/or display size numerical values for shapes with complex layouts.

## 2. Naming and Formatting

- **Variables, Arrays, and Hashes:** `snake_case`
- **Constants:** `UPPER_SNAKE_CASE`
- **Functions, Modules, and Classes:** `CamelCase`
- **Indentation:** 4 spaces (no tabs)
- **Punctuation:** Oxford commas
- **Spacing:** Minimal newlines between functions and logic shifts

## 3. Documentation

- **File Header:** *(Remember to update after major changes)*
  - Script Name:
  - Description:
  - Repository: https://github.com/em-sea/EmSCAD/
  - Copyright (C) *(year)* em-sea
  - SPDX-License-Identifier: GPL-3.0-or-later
- **As-Needed File Headers:** *(When non-obvious)*
  - Glossary:
  - Inspiration:
- **User Documentation:** Use precise user-facing instructions, options, and constraints.
- **Code Documentation:** Limit comments to explaining tricky logic, grouping major functionality, and tracking in-progress modifications. Use distinct colors for different geometries within the model.

## 4. 3D Printing and CAD

- **Tolerances:** Use dedicated clearance variables for sliding and attaching parts but allow 0 for testing.
- **Manifold Geometry:** Use `EPSILON = 0.02`.
