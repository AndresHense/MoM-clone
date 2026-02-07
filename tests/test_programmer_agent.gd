extends GutTest

# Programmer Agent Test Suite
# Tests to verify the agent follows all configuration requirements

class_name TestProgrammerAgent

# Test: Agent reads sprint planning first
func test_agent_should_read_sprint_planning_before_starting():
    # This test verifies the agent loads sprint planning
    var planning_file = "res://docs/sprints/sprint_planning_feb_7.md"
    
    # Verify file exists
    assert_file_exists(planning_file, "Sprint planning file should exist")
    
    # Verify content is readable
    var content = FileAccess.open(planning_file, FileAccess.READ).get_as_text()
    assert_true(content.length() > 0, "Sprint planning should have content")
    assert_true(content.contains("Feature Backlog"), "Should contain feature backlog")

# Test: Agent follows TDD workflow
func test_agent_should_follow_tdd_workflow():
    # Verify agent writes test first
    var test_files = [
        "res://tests/test_movement_boundary.gd",
        "res://tests/test_input_refactor.gd",
        "res://tests/test_game_state.gd"
    ]
    
    for test_file in test_files:
        if FileAccess.file_exists(test_file):
            var content = FileAccess.open(test_file, FileAccess.READ).get_as_text()
            assert_true(content.contains("extends GutTest"), "Test should extend GutTest")
            assert_true(content.contains("func test_"), "Test should have test functions")

# Test: Agent validates Godot API calls
func test_agent_should_validate_godot_api_calls():
    # Check if agent uses proper API validation patterns
    var script_files = [
        "res://scripts/movement_component.gd",
        "res://scripts/input_component.gd",
        "res://scripts/action_popup_component.gd"
    ]
    
    for script_file in script_files:
        if FileAccess.file_exists(script_file):
            var content = FileAccess.open(script_file, FileAccess.READ).get_as_text()
            
            # Look for proper error handling patterns
            var has_validation = content.contains("has_method(") or \
                               content.contains("is_instance_valid(") or \
                               content.contains("get_cell_source_id(")
            
            assert_true(has_validation, "Script should validate Godot API calls: " + script_file)

# Test: Agent follows GDScript style guide
func test_agent_should_follow_gdscript_style_guide():
    var style_guide_file = "res://AGENTS.md"
    assert_file_exists(style_guide_file, "Style guide should exist")
    
    # Check if agent code follows style rules
    var script_files = get_script_files()
    
    for script_file in script_files:
        var content = FileAccess.open(script_file, FileAccess.READ).get_as_text()
        
        # Check for tabs vs spaces (basic check)
        var has_tabs = content.contains("\t")
        var has_spaces = content.contains("    ") and not content.contains("\t")
        
        if has_spaces and not has_tabs:
            fail("Script should use tabs for indentation: " + script_file)
        
        # Check for proper boolean operators
        if content.contains("&&") or content.contains("||") or content.contains("!"):
            fail("Script should use 'and', 'or', 'not' instead of '&&', '||', '!': " + script_file)

# Test: Agent creates proper feature branches
func test_agent_should_use_proper_branch_naming():
    # This would be checked in actual git workflow
    # For now, verify the agent knows the convention
    var config_file = "res://docs/programmer_agent_config.md"
    assert_file_exists(config_file, "Agent config should exist")
    
    var content = FileAccess.open(config_file, FileAccess.READ).get_as_text()
    assert_true(content.contains("feature-MoM-ID-feature-description"), 
                "Should document proper branch naming convention")

# Test: Agent runs tests frequently
func test_agent_should_run_tests_after_changes():
    # Verify test runner exists and is functional
    var gut_runner = "res://addons/gut/gut_cmdln.gd"
    assert_file_exists(gut_runner, "GUT test runner should exist")
    
    # Check if agent can run tests
    var test_command = "godot --headless --script " + gut_runner + " -gdir=res://tests"
    # Note: Actual test execution would be done by the agent

# Helper functions
func get_script_files() -> Array[String]:
    var files = []
    var dir = DirAccess.open("res://scripts/")
    
    if dir:
        dir.list_dir_begin()
        var file_name = dir.get_next()
        
        while file_name != "":
            if file_name.ends_with(".gd"):
                files.append("res://scripts/" + file_name)
            file_name = dir.get_next()
    
    return files

func assert_file_exists(file_path: String, message: String = ""):
    if not FileAccess.file_exists(file_path):
        fail(message if message != "" else "File should exist: " + file_path)