# Source:  https://github.com/MakovWait/godots/blob/8e4eb2baa050/tests/cases/dir_extensions/list_dir_recursive/list_dir_test.gd
# Repo:    MakovWait/godots (star 816) | License: MIT | Collected: 2026-10-31
# Commit:  8e4eb2baa050
class_name GdUnitExampleTest
extends GdUnitTestSuite


func test_list_dir() -> void:
	var result := edir.list_recursive(
		"res://tests/cases/dir_extensions/list_dir_recursive/assets/1/"
	)
	assert_int(len(result)).is_equal(8)
	
	var files := result.filter(func(x: edir.DirListResult) -> bool: return x.is_file).map(func(x: edir.DirListResult) -> String: return x.file)
	assert_array(files).contains_exactly(["file.txt", "file2.txt", "file3.txt", "file3.txt", "file4.txt"])
	
	var dirs := result.filter(func(x: edir.DirListResult) -> bool: return x.is_dir).map(func(x: edir.DirListResult) -> String: return x.file)
	assert_array(dirs).contains_exactly(["sub-dir", "sub-dir-2", "sub-dir-3"])
	
	var raw_dirs := result.filter(func(x: edir.DirListResult) -> bool: return x.is_dir)
	assert_str(raw_dirs[0].path).is_equal(
		"res://tests/cases/dir_extensions/list_dir_recursive/assets/1/sub-dir"
	)
