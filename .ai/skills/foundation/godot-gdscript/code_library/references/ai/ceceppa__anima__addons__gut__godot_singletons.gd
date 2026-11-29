# Source:  https://github.com/ceceppa/anima/blob/f4a454ebd4d5/addons/gut/godot_singletons.gd
# Repo:    ceceppa/anima (star 769) | License: MIT | Collected: 2026-10-31
# Commit:  f4a454ebd4d5

# This file is auto-generated as part of the release process.  GUT maintainers
# should not change this file manually.
static var class_ref = [
	AccessibilityServer,
	AudioServer,
	CameraServer,
	ClassDB,
	DisplayServer,
	# excluded: EditorInterface,
	Engine,
	EngineDebugger,
	GDExtensionManager,
	# excluded: GDScriptLanguageProtocol,
	Geometry2D,
	Geometry3D,
	IP,
	Input,
	InputMap,
	JavaClassWrapper,
	JavaScriptBridge,
	Marshalls,
	NativeMenu,
	NavigationMeshGenerator,
	NavigationServer2D,
	NavigationServer2DManager,
	NavigationServer3D,
	NavigationServer3DManager,
	OS,
	Performance,
	PhysicsServer2D,
	PhysicsServer2DManager,
	PhysicsServer3D,
	PhysicsServer3DManager,
	ProjectSettings,
	RenderingServer,
	ResourceLoader,
	ResourceSaver,
	ResourceUID,
	TextServerManager,
	ThemeDB,
	Time,
	TranslationServer,
	WorkerThreadPool,
	XRServer
]
static var names := []
static func _static_init():
	for entry in class_ref:
		names.append(entry.get_class())
