# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/xr/openxr_hand_tracking_demo/hand_controller.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
extends XRController3D

# Check if we can use our palm pose or should fallback to our grip pose.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var controller_tracker : XRControllerTracker = XRServer.get_tracker(tracker)
	if controller_tracker:
		var new_pose : String = "palm_pose"
		var xr_pose : XRPose = controller_tracker.get_pose(new_pose)
		if not xr_pose or xr_pose.tracking_confidence == XRPose.XR_TRACKING_CONFIDENCE_NONE:
			new_pose = "grip"

		if pose != new_pose:
			pose = new_pose
