# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/regexlib/src/RegExLib.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420
extends Reference


# @param  string  pattern
# @param  string  subject
static func split(pattern, subject):
	var r = RegEx.new()
	r.compile(pattern)

	var result = []

	var matches = r.search_all(subject)
	if matches.size() > 0:
		var beginning = 0
		for rematch in matches:
			result.append(subject.substr(beginning, rematch.get_start() - beginning))
			beginning = rematch.get_end()
		var lastMatch = matches.pop_back()
		result.append(subject.substr(lastMatch.get_end(), subject.length()))
	else:
		result.append(subject)
	return result
