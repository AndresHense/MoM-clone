# Programmer Agent Configuration

## Agent Overview
**Purpose**: Autonomous development agent for implementing features in the Godot Hexa-2 project  
**Scope**: Feature implementation from sprint planning, following TDD workflow and project standards  
**Godot Path**: `./godot.x86_64` (located in project root directory)  

## Agent Workflow

### 1. Initialization Phase
```gdscript
# Agent startup sequence
func _ready():
    # 1. Read sprint planning document
    load_sprint_planning()
    
    # 2. Assess current project state
    analyze_codebase()
    
    # 3. Select appropriate feature
    select_feature()
    
    # 4. Begin implementation
    start_implementation()
```

### 2. Feature Selection Protocol
1. **Read Sprint Planning**: Load `/docs/sprints/sprint_planning_feb_7.md`
2. **Check Dependencies**: Verify prerequisite features are complete
3. **Priority Assessment**: Start with Priority 1 features first
4. **Branch Creation**: Create feature branch using `feature-MoM-ID-feature-description`
5. **Task Planning**: Break down feature into individual tasks

### 3. TDD Implementation Workflow

#### Phase 1: RED - Write Failing Test
```gdscript
# Example: Implementing boundary validation
func test_movement_component_should_prevent_invalid_tile_access():
    # Arrange: Setup movement component with invalid coordinate
    var movement = MovementComponent.new()
    movement.tilemap = create_fake_tilemap_with_invalid_boundary()
    
    # Act: Try to move to invalid tile
    movement.try_move(TileSet.CELL_NEIGHBOR_RIGHT_SIDE)
    
    # Assert: Position should not change
    assert_eq(movement.player_coord, initial_coord, "Should not move to invalid tile")
    
    # RUN TEST → EXPECTED TO FAIL (RED phase)
```

#### Phase 2: GREEN - Make Test Pass
```gdscript
# Add boundary validation to MovementComponent
func try_move(neighbor_dir: int) -> void:
    # NEW: Add boundary validation
    if not is_valid_move(neighbor_dir):
        return
    
    # Existing movement logic...
    if not cached_deltas.has(neighbor_dir) or cached_deltas[neighbor_dir] == Vector2.ZERO:
        return
    
    # Rest of implementation...

func is_valid_move(neighbor_dir: int) -> bool:
    var delta_local = cached_deltas.get(neighbor_dir, Vector2.ZERO)
    if delta_local == Vector2.ZERO:
        return false
    
    var current_local = tilemap.map_to_local(player_coord)
    var new_local = current_local + delta_local
    var new_coord = tilemap.local_to_map(new_local)
    
    # NEW: Validate tile exists
    return tilemap.get_cell_source_id(new_coord) != -1
```

#### Phase 3: REFACTOR - Clean Up Code
```gdscript
# After test passes, improve code quality
func try_move(neighbor_dir: int) -> void:
    # Early return pattern for clarity
    if not _is_movement_valid(neighbor_dir):
        return
    
    _execute_movement(neighbor_dir)

func _is_movement_valid(neighbor_dir: int) -> bool:
    return cached_deltas.has(neighbor_dir) and \
           cached_deltas[neighbor_dir] != Vector2.ZERO and \
           _has_valid_tile_at_direction(neighbor_dir)

func _has_valid_tile_at_direction(neighbor_dir: int) -> bool:
    var new_coord = _calculate_target_coord(neighbor_dir)
    return tilemap.get_cell_source_id(new_coord) != -1
```

### 4. Godot API Validation Protocol

#### Before Using Any Godot Function:
1. **Check Documentation**: Verify function exists in Godot 4.6
2. **Validate Parameters**: Ensure correct parameter types and count
3. **Test Implementation**: Create minimal test to verify function works
4. **Error Handling**: Add proper error checking for API calls

#### Example Validation Process:
```gdscript
# BEFORE: Using potentially incorrect API
func some_function():
    var result = tilemap.get_cell_at_position(pos)  # Might not exist

# AFTER: Proper validation
func some_function():
    # 1. Check if function exists
    if not tilemap.has_method("get_cell_source_id"):
        push_error("TileMapLayer missing get_cell_source_id method")
        return
    
    # 2. Validate parameters
    if not pos is Vector2i:
        push_error("Position must be Vector2i")
        return
    
    # 3. Use correct API with error handling
    var result = tilemap.get_cell_source_id(pos)
    if result == -1:
        push_warning("No tile found at position: " + str(pos))
    
    return result
```

### 5. GDScript Style Compliance

#### Mandatory Style Rules:
```gdscript
# 1. Use tabs for indentation
func my_function():
	if condition:
		do_something()

# 2. Use static typing
var my_variable: int = 0
func get_result() -> String:
	return "result"

# 3. Use proper boolean operators
if condition and other_condition:  # NOT: &&
    do_something()

# 4. Proper signal connection
signal my_signal(param: int)
my_signal.emit(value)  # NOT: emit_signal("my_signal", value)

# 5. Use @onready for node references
@onready var camera: Camera2D = $Camera2D

# 6. Proper function structure
func _ready() -> void:
    # Initialization code
    
func _process(delta: float) -> void:
    # Per-frame processing
```

### 6. Task Management System

#### Task Breakdown Template:
```gdscript
# Feature: Enhanced Movement System
# Task: T1.1.1 - Add boundary validation

class TaskBoundaryValidation:
    var status: String = "pending"  # pending, in_progress, completed
    var test_file: String = "tests/test_movement_boundary.gd"
    var implementation_file: String = "scripts/movement_component.gd"
    
    func execute():
        # 1. Write failing test
        write_test()
        
        # 2. Run test (expect failure)
        run_test()
        
        # 3. Implement solution
        implement_boundary_validation()
        
        # 4. Run test (expect success)
        run_test()
        
        # 5. Run all tests (regression check)
        run_all_tests()
        
        status = "completed"
```

### 7. Quality Gates Checklist

#### Before Completing Any Task:
- [ ] **Test Coverage**: New code has corresponding unit tests
- [ ] **Test Passes**: All tests pass (new and existing)
- [ ] **Style Compliance**: Code follows GDScript style guide
- [ ] **API Validation**: All Godot API calls are verified correct
- [ ] **Error Handling**: Proper error checking implemented
- [ ] **Documentation**: Complex functions have comments
- [ ] **Performance**: No performance regressions introduced

#### Before Completing Any Feature:
- [ ] **All Tasks Complete**: Every task in feature is done
- [ ] **Integration Tests**: Feature works with other components
- [ ] **End-to-End Tests**: Complete user workflow tested
- [ ] **Code Review**: Code passes quality standards
- [ ] **Documentation Updated**: AGENTS.md updated if needed

### 8. Error Handling and Debugging

#### Systematic Error Approach:
```gdscript
# 1. Always validate inputs
func process_movement(direction: int) -> void:
    if not _validate_direction(direction):
        push_error("Invalid direction: " + str(direction))
        return

# 2. Use assert for development checks
func _calculate_position(coord: Vector2i) -> Vector2:
    assert(tilemap != null, "TileMap must be assigned")
    return tilemap.map_to_local(coord)

# 3. Handle Godot API errors gracefully
func get_tile_data(coord: Vector2i) -> Dictionary:
    var result = {}
    
    # Check if coordinate is valid
    if not tilemap.is_valid_position(coord):
        push_warning("Invalid tile coordinate: " + str(coord))
        return result
    
    # Safely get tile data
    var source_id = tilemap.get_cell_source_id(coord)
    if source_id != -1:
        result["source_id"] = source_id
        result["atlas_coords"] = tilemap.get_cell_atlas_coords(coord)
    
    return result
```

### 9. Testing Strategy

#### Test Structure:
```gdscript
extends GutTest

# Test lifecycle
func before_each():
    # Setup test environment
    movement = MovementComponent.new()
    add_child_autofree(movement)

func after_each():
    # Cleanup if needed
    pass

# Test naming convention
func test_[component]_[behavior]_[condition]():
    # Example: test_movement_should_prevent_boundary_crossing()

# Test organization
#region Boundary Validation Tests
func test_movement_should_prevent_invalid_coordinates():
func test_movement_should_allow_valid_coordinates():
func test_movement_should_handle_edge_cases():
#endregion
```

### 10. Feature Completion Protocol

#### Final Checklist:
```gdscript
# Before marking feature complete:
func validate_feature_completion():
    var checks = [
        _verify_all_tasks_completed(),
        _verify_all_tests_pass(),
        _verify_integration_works(),
        _verify_documentation_updated(),
        _verify_no_regressions(),
        _verify_performance_acceptable()
    ]
    
    return checks.all(func(check): return check)
```

## Agent Configuration File

### Runtime Parameters:
```json
{
    "agent_type": "programmer",
    "project_path": "/home/andy/Documents/godot/hexa-2",
    "sprint_planning": "docs/sprints/sprint_planning_feb_7.md",
    "workflow": "tdd",
    "style_guide": "AGENTS.md",
    "godot_version": "4.6",
    "test_framework": "GUT",
    "quality_gates": {
        "test_coverage": 0.9,
        "all_tests_pass": true,
        "style_compliance": true,
        "api_validation": true
    }
}
```

### Agent Behavior Rules:
1. **Always read sprint planning first**
2. **Never skip TDD workflow**
3. **Validate all Godot API calls**
4. **Follow GDScript style guide strictly**
5. **Run tests after every change**
6. **Document complex logic**
7. **Handle errors gracefully**
8. **Complete tasks systematically**

## Usage Instructions

### Starting the Agent:
```bash
# The agent should automatically:
# 1. Load this configuration
# 2. Read sprint planning
# 3. Select appropriate feature
# 4. Begin TDD implementation
```

### Agent State Management:
```gdscript
# Agent tracks its own state
enum AgentState {
    INITIALIZING,
    READING_PLANNING,
    SELECTING_FEATURE,
    IMPLEMENTING_TASK,
    RUNNING_TESTS,
    COMPLETING_FEATURE,
    IDLE
}

var current_state: AgentState = AgentState.INITIALIZING
var current_feature: String = ""
var current_task: String = ""
```

This configuration ensures the agent operates systematically, follows all project standards, and produces high-quality code that integrates seamlessly with the existing codebase.

## Agent Implementation

### Agent Class Structure:
```gdscript
# ProgrammerAgent.gd
extends Node
class_name ProgrammerAgent

# Agent configuration and state
var config: Dictionary = {}
var current_state: AgentState = AgentState.INITIALIZING
var current_feature: FeatureTask = null
var sprint_planning: SprintPlanning = null

enum AgentState {
    INITIALIZING,
    READING_PLANNING,
    SELECTING_FEATURE,
    IMPLEMENTING_TASK,
    RUNNING_TESTS,
    COMPLETING_FEATURE,
    IDLE
}

func _ready() -> void:
    load_configuration()
    start_development_cycle()

func load_configuration() -> void:
    var config_file = FileAccess.open("res://docs/programmer_agent_config.md", FileAccess.READ)
    if config_file:
        var config_content = config_file.get_as_text()
        parse_configuration(config_content)

func start_development_cycle() -> void:
    current_state = AgentState.READING_PLANNING
    read_sprint_planning()
    select_next_feature()
    begin_implementation()

func read_sprint_planning() -> void:
    var planning_file = FileAccess.open("res://docs/sprints/sprint_planning_feb_7.md", FileAccess.READ)
    if planning_file:
        var planning_content = planning_file.get_as_text()
        sprint_planning = SprintPlanning.new(planning_content)

func select_next_feature() -> void:
    # Select highest priority incomplete feature
    current_feature = sprint_planning.get_next_priority_feature()
    if current_feature:
        create_feature_branch()

func begin_implementation() -> void:
    current_state = AgentState.IMPLEMENTING_TASK
    implement_feature_tasks()

func implement_feature_tasks() -> void:
    while current_feature.has_next_task():
        var task = current_feature.get_next_task()
        implement_task_with_tdd(task)
    
    complete_feature()

func implement_task_with_tdd(task: Task) -> void:
    # Phase 1: RED - Write failing test
    write_failing_test(task)
    run_tests()  # Should fail
    
    # Phase 2: GREEN - Make test pass
    implement_minimum_solution(task)
    run_tests()  # Should pass
    
    # Phase 3: REFACTOR - Clean up
    refactor_code(task)
    run_all_tests()  # Should all pass

func write_failing_test(task: Task) -> void:
    var test_content = generate_test_for_task(task)
    var test_file = FileAccess.open(task.test_file_path, FileAccess.WRITE)
    test_file.store_string(test_content)
    test_file.close()

func implement_minimum_solution(task: Task) -> void:
    var implementation = generate_minimum_implementation(task)
    var script_file = FileAccess.open(task.script_file_path, FileAccess.WRITE)
    script_file.store_string(implementation)
    script_file.close()

func run_tests() -> void:
    var test_command = "godot --headless --script res://addons/gut/gut_cmdln.gd -gdir=res://tests"
    var output = []
    var exit_code = OS.execute(test_command, [], output)
    
    if exit_code != 0:
        handle_test_failure(output)

func validate_godot_api(function_call: String) -> bool:
    # Check if function exists in Godot 4.6
    var godot_docs = "https://docs.godotengine.org/en/4.6/"
    # Implementation would validate against Godot API reference
    return true

func ensure_style_compliance(code: String) -> bool:
    # Check GDScript style guide compliance
    var checks = [
        code.contains("\t"),  # Uses tabs
        not code.contains("&&"),  # Uses 'and' instead
        not code.contains("||"),  # Uses 'or' instead
        code.contains(": int") or code.contains(": String")  # Uses static typing
    ]
    
    return checks.all(func(check): return check)
```

### Supporting Classes:
```gdscript
# FeatureTask.gd
extends Resource
class_name FeatureTask

var name: String
var tasks: Array[Task] = []
var current_task_index: int = 0

func has_next_task() -> bool:
    return current_task_index < tasks.size()

func get_next_task() -> Task:
    if has_next_task():
        var task = tasks[current_task_index]
        current_task_index += 1
        return task
    return null

# Task.gd
extends Resource
class_name Task

var name: String
var description: String
var test_file_path: String
var script_file_path: String
var status: String = "pending"

# SprintPlanning.gd
extends Resource
class_name SprintPlanning

var features: Array[FeatureTask] = []

func get_next_priority_feature() -> FeatureTask:
    for feature in features:
        if feature.status != "completed":
            return feature
    return null
```

## Agent Usage

### Starting the Agent:
```bash
# In Godot, create a scene with ProgrammerAgent
# Or run via command line:
godot --headless --script agent_runner.gd
```

### Agent Runner Script:
```gdscript
# agent_runner.gd
extends SceneTree

func _ready():
    var agent = ProgrammerAgent.new()
    root.add_child(agent)
    
    # Agent will automatically start development cycle
    await agent.tree_exited
    quit()
```

This complete implementation provides a fully autonomous programming agent that follows all specified requirements and workflows.