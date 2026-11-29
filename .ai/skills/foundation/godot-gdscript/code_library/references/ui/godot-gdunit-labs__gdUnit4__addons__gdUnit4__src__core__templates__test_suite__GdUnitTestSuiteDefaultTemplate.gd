# Source:  https://github.com/godot-gdunit-labs/gdUnit4/blob/e031bd41368135246d1e9bedb4e9556d39cc026f/addons/gdUnit4/src/core/templates/test_suite/GdUnitTestSuiteDefaultTemplate.gd
# Repo:    godot-gdunit-labs/gdUnit4 (star 1283) | License: MIT | Collected: 2026-10-29
# Commit:  e031bd413681
class_name GdUnitTestSuiteDefaultTemplate
extends RefCounted

const DEFAULT_TEMP_TS_GD = """
	# GdUnit generated TestSuite
	class_name ${suite_class_name}
	extends GdUnitTestSuite
"""
const DEFAULT_TEMP_TS_CS = """
	// GdUnit generated TestSuite

	using Godot;
	using GdUnit4;

	namespace ${name_space}
	{
		using static Assertions;
		using static Utils;

		[TestSuite]
		public class ${suite_class_name}
		{
			// TestSuite generated from
			private const string sourceClazzPath = "${source_resource_path}";

		}
	}
"""
