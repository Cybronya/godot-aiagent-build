# Source:  https://github.com/godot-fun/godot-start/blob/115fc06e42f34109b7a0db34e930933c803d8838/zfoo/util/StringUtils.gd
# Repo:    godot-fun/godot-start (star 1106) | License: MIT | Collected: 2026-10-29
# Commit:  115fc06e42f3
extends Object

const ArrayUtils = preload("res://zfoo/util/ArrayUtils.gd")

const EMPTY: String = ""
const EMPTY_JSON: String = "{}"

# Checks if a String is empty ("") or null
static func isEmpty(s: String) -> bool:
	return s == null or s.length() == 0


# 检查是否为空的字符串
static func isBlank(s: String) -> bool:
	if isEmpty(s):
		return true
	
	if isEmpty(s.strip_edges(true, true)):
		return true
		
	return false

# 格式化字符串
static func format(template: String, args: Array) -> String:
	if isEmpty(template) or ArrayUtils.isEmpty(args):
		return template
	return template.format(args, EMPTY_JSON)

