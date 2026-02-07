# AGENTS.md - Godot Hexa-2 Project Guide

This file provides concise, actionable guidance for AI coding agents working in this repository.

## Quick summary

- Engine: Godot 4.6 (project targets Godot 4.6 — consult https://docs.godotengine.org/en/4.6/)
- Godot Executable: `./godot.x86_64` (located in project root)
- Run tests: `./godot.x86_64 --headless --script res://addons/gut/gut_cmdln.gd -gdir=res://tests`
- Testing: GUT (https://gut.readthedocs.io/en/v9.5.0/) — tests live in `/tests/`
- Workflow: Test-Driven Development (TDD). Write tests before implementing features.

## Project Guidelines

### General GDScript Guidelines

- Always generate valid GDScript for Godot 4.6, prioritizing indentation-based syntax (Python-like).
- Use static typing where possible (e.g., `: int`, `-> void`) for clarity and runtime error prevention.
- Avoid boolean operators `&&`, `||`, `!`; prefer `and`, `or`, `not`.
- Use `self.` only when necessary to access dynamic members.
- Validate types with `is` or `as` for safe handling.
- Use `assert` for debug checks without side effects.
- Free nodes with `queue_free()` instead of `free()`.
- Keep lines under 100 characters (ideal 80) for readability.
- **Language consistency**: Use English for all comments and documentation.
- **Comment style**: Use `#` with a space after, prefer clear, concise descriptions.
- **Code review**: All code should pass GDScript review agent checks before finalization.

### Code Style & Indentation

- Use **tabs** (not spaces) for indentation. Each block level (`if`, `for`, `func`, `class`) adds one tab.
- Correct indentation:
  ```gdscript
  func _ready():
  	if condition:
  		print("Hello")
  	else:
  		print("Goodbye")
  ```
- Do not mix tabs and spaces; avoid inconsistent or excessive indentation.
- For continuation lines (multi-line): Use 2 tabs to distinguish from blocks.
  ```gdscript
  effect.interpolate_property(sprite, "transform/scale",
  		sprite.get_scale(), Vector2(2.0, 2.0), 0.3,
  		Tween.TRANS_QUAD, Tween.EASE_OUT)
  ```
- For multi-line arrays/dicts/enums: Use 1 tab for items with trailing comma.
  ```gdscript
  var array = [
  	1,
  	2,
  	3,
  ]
  ```
- No trailing comma for single-line lists: `var array = [1, 2, 3]`
- Spacing: One space around operators (`=`, `+`, etc.) and after commas. No extra space in dict refs or calls: `dict["key"] = 5`
- Quotes: Double by default (`"hello"`); single if avoiding escapes (`'hello "world"'`).
- Numbers: Do not omit zeros in floats (`0.5`, not `.5`); use `_` for readability (`1_000_000`).
- One statement per line; avoid combining (e.g., `if x: y = 0`).
- Parentheses: Only when needed for order or multi-line.
- Blank lines: Two between funcs/classes; one inside funcs for logical sections.
- Comments: `#` for normal (with space); `##` for docs. Use `#region` / `#endregion` without leading space.

### Syntax & Operators

- Keywords: `if`, `elif`, `else`, `for`, `while`, `match`, `func`, `class`, `extends`, `signal`, `var`, `const`, `enum`.
- Operators: Arithmetic (`+`, `-`, `*`, `/`, `%`, `**`), comparison (`==`, `!=`, `<`, `>`), logical (`and`, `or`, `not`), bitwise (`&`, `|`, `^`, `~`, `<<`, `>>`), assignment (`=`, `+=`).
- Literals: `null`, `true`/`false`, ints (`45`, `0x8f51`), floats (`3.14`), strings (`"hi"`), arrays (`[1,2]`), dicts (`{"key": "val"}`).
- Signals: `signal name(args)`; emit with `.emit()`; connect with `.connect()`.
- Await: Use to pause on signals/coroutines: `await $Button.button_up`
- Callable.bind(): For extra args in connections.

### Code Structure & Best Practices

- Code order: `@tool`/icon/static_unload, `class_name`, `extends`, `## doc`, signals, enums, consts, static vars, `@export` vars, regular vars, `@onready` vars, `_static_init()`, static funcs, virtual overrides (`_init`, `_ready`, `_process`), custom methods, inner classes.
- Example structure:
  ```gdscript
  @tool
  class_name MyClass
  extends Node
  ## Description
  signal my_signal
  enum {A, B}
  const MAX = 10
  @export var speed: int
  @onready var node := get_node("Child") as Node
  func _init():
  	print("Init")
  func _ready():
  	print("Ready")
  ```
- Inner classes: `class Inner: var x = 0`
- Funcs: `func name(param: int = 0) -> void:`
- Avoid errors: Use `has_method()` before calls; `weakref()` for cycles; `is_instance_valid()` for objects.
- Naming: `snake_case` for funcs/vars/files (`my_func.gd`); `PascalCase` for classes/nodes (`MyClass`); `CONSTANT_CASE` for consts/enums.
- Regions: `#region Section` / `#endregion` to collapse code.
- Initialization: Order vars; avoid circulars.
- Use `for-in` for simple loops; verify types in duck typing.
- Explicit types and return annotations (e.g., `func _ready() -> void`). Use `@export` for inspector-exposed vars.
- Declare signals at top-level with descriptive parameter names. See `scripts/input_component.gd`.

### Common Indentation Errors & Handling

- Always check consistency: Blocks must align perfectly.
- Do not align vertically with extra spaces.
- For multi-line ternaries, use parentheses: `var x = ("a" if cond else "b")`
- When generating code, verify indentation mentally: Each nesting level adds 1 tab.

### Architecture

- Component-based: main logic lives under `scripts/` (Border, Movement, Input, ActionPopup). Scenes in `scenes/` compose those components.
- Hex grid specifics: pointy-top hexes; neighbor deltas are cached for performance. See `scripts/movement_component.gd`.

### Build and Test

- No traditional build; Godot runs scenes directly.
- Godot Executable: `./godot.x86_64` (located in project root)
- Run all GUT tests (from project root):

```bash
# Run all tests headless
./godot.x86_64 --headless --script res://addons/gut/gut_cmdln.gd -gdir=res://tests

# Run tests for a specific directory
./godot.x86_64 --headless --script res://addons/gut/gut_cmdln.gd -gdir=res://tests/test_directory

# Note: GUT 9.6.0 doesn't support -ginclude flag for filtering by test name
# Instead, organize tests in separate files and use -gdir to run specific directories
```

- Use the GUT panel in the editor for interactive runs. Agents should attempt to run tests automatically when making changes.

### Project Conventions (repo-specific)

- TDD-first: add tests under `/tests/` for each new feature or bugfix. Tests should extend GutTest and use simple fakes/doubles for external dependencies. See `tests/test_action_popup_component.gd`.
- Keep changes minimal and focused: prefer fixing root cause over surface patches.
- Use `@onready` for node references and `.instantiate()` to create scenes.

### Git Workflow for Features

- **Feature branch creation**: When starting a new feature, create a branch with naming convention: `feature-MoM-ID-feature-description`
  - Example: `feature-MoM-1-add-player-movement`
  - commit Example `Mom-2-add-up-movement`
  - commit Example `Mom-3-add-down-movement`
  - commit Example `Mom-4-add-left-movement`
  - commit Example `Mom-5-add-right-movement`
  - feature Example `feature-MoM-6-add-menu-popup`
- **Commit workflow**: For each commit within the feature:
  1. Create a new branch from the feature branch
  2. Make your changes and commit
  3. Run tests to ensure they pass
  4. Merge the commit branch back to the feature branch
- **Feature completion**: When the feature is complete, merge the feature branch to master
- **Testing requirement**: All commits must pass the test suite before merging

### Integration Points

- No external backend services. Integration points are Godot scenes, TileSet/TileMap usage, and the included GUT addon at `addons/gut/`.

### Security & Repo Hygiene

- Avoid committing large exported binaries or secrets. The repo contains `godot.x86_64` for convenience — do not modify it.
- Be careful when editing assets under `assets/` and `themes/` — changes may affect scenes visually and in tests.

## Testing Expectations for Agents

- Always add or update tests for any logic change. Aim for small, focused unit tests first, then integration-like scene tests if needed.
- Run the test suite locally (headless) after changes and report failures with stack traces.

## Useful paths/examples

- Core scripts: `scripts/border_component.gd`, `scripts/movement_component.gd`, `scripts/input_component.gd`, `scripts/action_popup_component.gd`
- Tests: `tests/` (e.g., `tests/test_action_popup_component.gd`)
- Scenes: `scenes/` (popup scenes and UI scenes)

If anything in this guide is unclear or you want additional conventions added, tell me which area to expand.
