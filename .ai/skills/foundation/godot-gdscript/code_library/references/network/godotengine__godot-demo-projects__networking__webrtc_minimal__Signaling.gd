# Source:  https://github.com/godotengine/godot-demo-projects/blob/b761b4cd5718a7118f2c95eb55f181d0a5f004f1/networking/webrtc_minimal/Signaling.gd
# Repo:    godotengine/godot-demo-projects (star 9711) | License: MIT | Collected: 2026-10-26
# Commit:  b761b4cd5718
# A local signaling server. Add this to autoloads with name "Signaling" (/root/Signaling)
extends Node

# We will store the two peers here.
var peers: Array[String] = []

func register(path: String) -> void:
	assert(peers.size() < 2)
	peers.push_back(path)
	if peers.size() == 2:
		get_node(peers[0]).peer.create_offer()


func _find_other(path: String) -> String:
	# Find the other registered peer.
	for p in peers:
		if p != path:
			return p

	return ""


func send_session(path: String, type: String, sdp: String) -> void:
	var other := _find_other(path)
	assert(not other.is_empty())
	get_node(other).peer.set_remote_description(type, sdp)


func send_candidate(path: String, media: String, index: int, sdp: String) -> void:
	var other := _find_other(path)
	assert(not other.is_empty())
	get_node(other).peer.add_ice_candidate(media, index, sdp)
