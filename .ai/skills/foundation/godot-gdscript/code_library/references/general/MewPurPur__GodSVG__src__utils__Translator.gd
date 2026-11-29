# Source:  https://github.com/MewPurPur/GodSVG/blob/52ad7944fcf981e80aee50b97022617a8b898905/src/utils/Translator.gd
# Repo:    MewPurPur/GodSVG (star 2784) | License: MIT | Collected: 2026-10-28
# Commit:  52ad7944fcf9
## A wrapper around basic TranslationServer methods.
## The update_translations.gd script collects strings from all Translator methods used across the codebase.
@abstract class_name Translator

static func translate(string: String) -> String:
	return TranslationServer.translate(string)

static func translate_with_object(string: String, object: Translation) -> String:
	return object.get_message(string)
