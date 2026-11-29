# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_request_use_item.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## One-shot request tag: "use this item". Added to the active item by
## [ItemsSystem]'s input subsystem when the use key is pressed; consumed (and
## removed via [code]cmd[/code]) by the request-use subsystem, which dispatches
## the item's [member C_Item.action].
##
## Request components decouple [i]asking[/i] from [i]doing[/i]: anything can add
## this tag (input, AI, a network message) and exactly one system honors it.
class_name C_RequestUseItem
extends Component
