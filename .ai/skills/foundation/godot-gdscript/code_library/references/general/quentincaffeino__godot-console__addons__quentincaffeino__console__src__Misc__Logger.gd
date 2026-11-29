# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/src/Misc/Logger.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends Reference


enum TYPE \
{
	DEBUG,
	INFO,
	WARNING,
	ERROR,
	NONE
}


# @var  int
var logLevel = TYPE.WARNING


# @param    int  in_log_level
# @returns  Log
func set_log_level(in_log_level):
	logLevel = in_log_level
	return self

# Example usage:
# ```gdscript
# Console.Log.log("Hello world!", Console.Log.TYPE.INFO)
# ```
#
# @param    String  message
# @param    int     type
# @returns  Log
func log(message, type = TYPE.INFO):
	match type:
		TYPE.DEBUG:   debug(message)
		TYPE.INFO:    info(message)
		TYPE.WARNING: warn(message)
		TYPE.ERROR:   error(message)
	return self


# @param    String  message
# @returns  Log
func debug(message):
	if logLevel <= TYPE.DEBUG:
		Console.write_line('[color=green][DEBUG][/color] ' + str(message))
	return self


# @param    String  message
# @returns  Log
func info(message):
	if logLevel <= TYPE.INFO:
		Console.write_line('[color=blue][INFO][/color] ' + str(message))
	return self


# @param    String  message
# @returns  Log
func warn(message):
	if logLevel <= TYPE.WARNING:
		Console.write_line('[color=yellow][WARNING][/color] ' + str(message))
	return self


# @param    String  message
# @returns  Log
func error(message):
	if logLevel <= TYPE.ERROR:
		Console.write_line('[color=red][ERROR][/color] ' + str(message))
	return self
