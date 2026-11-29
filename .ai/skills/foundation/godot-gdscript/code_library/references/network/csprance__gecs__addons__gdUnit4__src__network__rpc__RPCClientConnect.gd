# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/addons/gdUnit4/src/network/rpc/RPCClientConnect.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
class_name RPCClientConnect
extends RPC

var _client_id: int


func with_id(id: int) -> RPCClientConnect:
	_client_id = id
	return self


func client_id() -> int:
	return _client_id
