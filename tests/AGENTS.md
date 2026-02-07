# AGENTS.md - Godot Hexa-2 Debugging & Testing Guide

This file provides specialized guidance for AI debugging agents working in this repository's test suite.

## Quick Summary
- **Primary Issue**: Massive TileSet atlas source errors causing runtime failures
- **Error Pattern**: `ERROR: Cannot create tile. The tile is outside the texture or tiles are already present in the space the tile would cover.`
- **Error Location**: `scene/resources/2d/tile_set.cpp:4985` and related TileSet operations
- **Testing Framework**: GUT 9.5.0 for Godot 4.6
- **Debug Strategy**: Test-Driven Debugging (TDD) - isolate TileSet issues, create guard tests, fix systematically

## Test-Driven Development (TDD) Workflow

**IMPORTANT**: This project follows a strict TDD workflow. All debugging and feature development must follow this cycle:

### The TDD Cycle (Red → Green → Refactor)

1. **RED Phase** - Write the test first
   - Create a test that describes the expected behavior
   - Run the test and verify it FAILS (this confirms the test is valid)
   - The failing test documents the bug/feature requirement

2. **GREEN Phase** - Make the test pass
   - Write the minimum code needed to make the test pass
   - Run the test and verify it PASSES
   - Don't worry about code quality yet, just make it work

3. **REFACTOR Phase** - Clean up
   - Improve the code while keeping tests green
   - Remove duplication, improve naming, optimize if needed
   - Run all tests to ensure nothing broke

### TDD Example: Fixing a Bug

```gdscript
# Step 1: Write failing test (RED)
func test_action_popup_should_start_hidden():
    var popup = load("res://scenes/action_popup.tscn").instantiate()
    add_child_autofree(popup)
    assert_false(popup.visible, "Popup should not be visible at startup")
    # RUN TEST → FAILS (popup is visible, bug confirmed)

# Step 2: Fix the bug (GREEN)
# In scenes/action_popup.tscn, add visible = false
# RUN TEST → PASSES

# Step 3: Refactor if needed (REFACTOR)
# Code is clean, no refactoring needed
# All tests still pass
```

### Why TDD?

- **Documentation**: Tests describe what the code should do
- **Safety Net**: Tests catch regressions immediately
- **Design**: Writing tests first forces better API design
- **Confidence**: Green tests mean the code works as intended

### TDD Rules

1. **Never write production code without a failing test first**
2. **Write only enough test code to fail** (not compile error, test assertion failure)
3. **Write only enough production code to pass the test**
4. **Run tests frequently** - after every small change
5. **Keep tests fast** - they should run in seconds

## Current Critical Errors (from logs)

### TileSet Atlas Source Errors
The project is experiencing hundreds of TileSet-related errors:

```
ERROR: Cannot create tile. The tile is outside the texture or tiles are already present in the space the tile would cover.
   at: create_tile (scene/resources/2d/tile_set.cpp:4985)
ERROR: The TileSetAtlasSource atlas has no tile at (X, Y).
   at: has_alternative_tile (scene/resources/2d/tile_set.cpp:5437)
ERROR: TileSetAtlasSource has no tile at (X, Y).
   at: create_alternative_tile (scene/resources/2d/tile_set.cpp:5385)
```

**Affected Coordinates**: Multiple tile coordinates including (17,25), (34,25), (35,25), (16,26), etc.

**Root Cause Analysis Needed**:
1. TileSet texture atlas configuration issues
2. Invalid tile coordinates being accessed
3. Missing or corrupted tile data in TileSet resources
4. Possible TileSet version compatibility issues

## Specialized Debugging Agent Guidelines

### Core Responsibilities
- **Error Analysis**: Parse Godot logs, identify patterns, trace root causes
- **Test Creation**: Write focused GUT tests to isolate and reproduce specific errors
- **Guard Implementation**: Create protective tests that prevent regression
- **Systematic Fixes**: Apply fixes in order of dependency, validate with tests

### Debugging Methodology (TDD-Based)

All debugging follows the TDD cycle: **Write Failing Test → Fix Bug → Verify All Tests Pass**

#### Phase 1: Write Failing Test (RED)
```gdscript
# First, create a test that reproduces the bug
extends GutTest

func test_bug_action_popup_visible_at_startup():
    # This test documents the bug: popup should be hidden but it's visible
    var popup = load("res://scenes/action_popup.tscn").instantiate()
    add_child_autofree(popup)
    
    # This assertion will FAIL initially (bug exists)
    assert_false(popup.visible, "Popup should NOT be visible at startup")
    
    # RUN: godot --headless --script res://addons/gut/gut_cmdln.gd
    # EXPECT: Test fails - this confirms we have a valid test
```

#### Phase 2: Fix the Bug (GREEN)
```gdscript
# Fix the minimum code to make the test pass
# In scenes/action_popup.tscn:
# Add: visible = false

# Re-run test
# EXPECT: Test passes - bug is fixed!
```

#### Phase 3: Verify No Regressions (REFACTOR)
```gdscript
# Run ALL tests to ensure the fix didn't break anything
# godot --headless --script res://addons/gut/gut_cmdln.gd

# All tests should pass before considering the fix complete
```

#### 1. Error Isolation Strategy (TDD Approach)
```gdscript
# Always start with a failing test that isolates the error
extends GutTest

func test_tileset_atlas_coordinates_validation():
    # Test: Verify all accessed coordinates are valid
    # This test will initially FAIL with the specific error
    var tilemap = TileMapLayer.new()
    # Add specific coordinate validation tests
    
func test_tileset_texture_boundaries():
    # Test: Ensure tile creation stays within texture bounds
    # Implement boundary checking logic
```

#### 2. Protective Testing
```gdscript
# Create guards that catch errors early
extends GutTest

func test_tilemap_guard_prevents_invalid_access():
    var guard = TilemapGuard.new()
    assert_true(guard.validate_coordinates(test_coord))
    # Add comprehensive validation tests
```

#### 3. Error Reproduction Tests
```gdscript
# Tests that specifically reproduce logged errors
extends GutTest

func test_reproduce_tileset_creation_error():
    # Reproduce the exact error conditions from logs
    # Use assert_engine_error to catch expected errors
    assert_engine_error("create_tile")
```

### GUT-Specific Debugging Techniques

#### Error Tracking (GUT 9.5.0+)
```gdscript
func test_tileset_error_handling():
    # Use GUT's error tracking capabilities
    assert_engine_error("create_tile")  # Catch engine errors
    assert_push_error("custom_error")   # Catch push_error calls
    
    # Get all errors for detailed analysis
    var errors = get_errors()
    assert_eq(errors.size(), expected_count)
```

#### Test Structure for Debugging
```gdscript
extends GutTest

# Test lifecycle for debugging
func before_each():
    # Setup minimal test environment
    # Clear any previous error state
    
func after_each():
    # Cleanup and verify no unexpected errors
    # Check for leaked resources or state

# Debug-focused test naming
func test_[COMPONENT]_[ERROR_TYPE]_[SPECIFIC_CONDITION]():
    # Example: test_tileset_atlas_invalid_coordinates_17_25()
```

### Project-Specific Debug Targets

#### High Priority Components
1. **TileSet/TileMapLayer**: Core of all current errors
2. **MovementComponent**: Depends on valid tilemap data
3. **BorderComponent**: Renders based on tile coordinates
4. **InputComponent**: Triggers tile-based actions

#### Existing Test Infrastructure
- `test_tilemap_guard.gd`: Already has some protective logic
- `fake_tilemap.gd`: Test double for tilemap operations
- `test_action_popup_component.gd`: UI component testing

### Debug Workflow (Strict TDD)

Every bug fix MUST follow this TDD cycle:

#### Phase 1: Write Failing Test (RED) ⏱️ 5-10 min
1. **Analyze the error** from Godot logs
2. **Create a test** that reproduces the exact error
3. **Run the test** and verify it FAILS (RED phase complete)
4. **Document the expected behavior** in test comments

**Example**: 
```gdscript
func test_tileset_should_not_create_invalid_tiles():
    # Arrange: Setup invalid coordinate
    var invalid_coord = Vector2i(17, 25)
    
    # Act & Assert: Should fail gracefully
    assert_engine_error("create_tile", "Invalid coord should error")
    tileset_atlas_source.create_tile(invalid_coord)
    
    # RUN: Test FAILS - confirms bug exists
```

#### Phase 2: Fix the Bug (GREEN) ⏱️ 5-10 min
1. **Implement the minimum fix** to make the test pass
2. **Run the test** - it should PASS (GREEN phase complete)
3. **Do NOT refactor yet** - focus only on making it work

**Example**:
```gdscript
# In node_2d.tscn: Remove invalid tile entries
# Re-run test: PASSES - bug is fixed!
```

#### Phase 3: Run All Tests (REFACTOR CHECK) ⏱️ 2-5 min
1. **Run full test suite**: `godot --headless --script res://addons/gut/gut_cmdln.gd`
2. **Verify no regressions**: All existing tests should still pass
3. **If any test fails**: Fix before proceeding (the fix broke something)
4. **Refactor if needed**: Improve code quality while keeping tests green

#### Phase 4: Guard Implementation (Optional but Recommended)
1. **Add regression tests** to prevent the bug from returning
2. **Document the fix** in code comments
3. **Commit the fix** with test-first evidence

### TDD Success Metrics

- ✅ Every bug fix has a corresponding failing test first
- ✅ Test coverage increases or stays the same (never decreases)
- ✅ All tests pass before committing
- ✅ No production code without test coverage

### GUT Test Commands for Debugging

#### Run Specific Error-Related Tests
```bash
# Run only tileset-related tests
godot --headless --script res://addons/gut/gut_cmdln.gd -ginclude=tileset

# Run guard tests
godot --headless --script res://addons/gut/gut_cmdln.gd -ginclude=guard

# Run with detailed output
godot --headless --script res://addons/gut/gut_cmdln.gd -ginclude=debug --gut_verbose
```

#### Error Tracking Configuration
```json
// .gutconfig.json for error debugging
{
    "failure_error_types": ["engine", "gut", "push_error"],
    "no_error_tracking": false,
    "log_level": 3
}
```

### TDD Debugging Best Practices

#### Rule #1: Test First, Always
- **NEVER** write or modify production code without a failing test first
- **ALWAYS** run the test and watch it fail before fixing
- **ALWAYS** run all tests after fixing to check for regressions
- If you can't write a test for it, you don't understand the bug well enough

#### Rule #2: One Test Per Bug
- Each test should verify ONE specific behavior or bug
- Test names should describe the expected behavior: `test_[what]_[should]_[when]`
- Keep tests small and focused (5-15 lines)

#### Rule #3: Tests Are Documentation
- Tests document what the code SHOULD do
- Write clear assertion messages: `assert_true(x, "Player should move when popup is closed")`
- Include comments explaining the bug being tested

#### Rule #4: Red-Green-Refactor Cycle
```gdscript
# 1. RED: Write failing test
func test_bug_popup_starts_visible():
    var popup = load("res://scenes/action_popup.tscn").instantiate()
    assert_false(popup.visible, "Popup should start hidden")
    # RUN → FAILS (confirms bug)

# 2. GREEN: Minimum fix
# In action_popup.tscn: Add visible = false

# 3. REFACTOR: Run all tests
# godot --headless --script res://addons/gut/gut_cmdln.gd
# All tests pass → Done!
```

#### Rule #5: Regression Prevention
- After fixing a bug, the test stays in the test suite forever
- Tests prevent the same bug from returning
- If a test starts failing later, you've introduced a regression

### Integration with Main Project

#### Coordination with Main AGENTS.md
- This debugging guide complements the main project AGENTS.md
- Follow main project coding standards in all test code
- Use same component architecture patterns in tests

#### Test Coverage Goals
- 100% coverage for all error-prone tile operations
- Comprehensive boundary condition testing
- Complete validation of all accessed coordinates

## Current Test Files Analysis

### Existing Tests Status
- `test_tilemap_guard.gd`: Partial guard implementation, needs enhancement
- `fake_tilemap.gd`: Basic test double, may need tileset error simulation
- `test_action_popup_component.gd`: UI tests, likely unaffected by tileset errors

### Immediate Action Items
1. Enhance `test_tilemap_guard.gd` with comprehensive coordinate validation
2. Create new tests specifically for TileSet atlas source errors
3. Add tests that reproduce the exact error conditions from logs
4. Implement safe coordinate access patterns in existing components

## Debug Agent Success Criteria

### Error Resolution
- All TileSet atlas source errors eliminated
- No engine errors during normal gameplay
- Clean Godot logs with only legitimate warnings

### Test Coverage
- Comprehensive tests for all tile operations
- Guard tests prevent error regression
- Performance tests ensure no degradation

### Code Quality
- All fixes follow project GDScript guidelines
- Tests are maintainable and well-documented
- Debug code doesn't affect production performance

## TDD Checklist for Every Bug Fix

Before starting any bug fix:
- [ ] I understand the bug and can reproduce it
- [ ] I can write a test that fails because of the bug
- [ ] I know what the expected behavior should be

During the fix:
- [ ] I wrote the failing test first (RED)
- [ ] I ran the test and watched it fail
- [ ] I implemented the minimum code to make it pass (GREEN)
- [ ] I ran all tests to check for regressions (REFACTOR)

After the fix:
- [ ] The new test passes
- [ ] All existing tests still pass
- [ ] The code is clean and well-documented
- [ ] The test serves as regression prevention

---

This specialized debugging agent **MUST** follow strict TDD principles:
1. **Write the failing test first**
2. **Watch it fail** (this validates the test)
3. **Fix the bug** with minimum code
4. **Verify all tests pass**
5. **Never skip the test-first step**

**Example of CORRECT workflow** (action_popup bug):
```
1. Write test_action_popup_starts_hidden() → FAILS (RED)
2. Add visible = false to scene → PASSES (GREEN)  
3. Run all tests → ALL PASS (REFACTOR CHECK)
4. Done! Bug is fixed with test coverage
```

**Example of INCORRECT workflow** (what NOT to do):
```
❌ Don't: Fix the bug first, then write the test
❌ Don't: Skip running tests after fixing
❌ Don't: Write tests after the fix "to document it"
```

Remember: **The test is the specification. If there's no test, there's no bug fix.**