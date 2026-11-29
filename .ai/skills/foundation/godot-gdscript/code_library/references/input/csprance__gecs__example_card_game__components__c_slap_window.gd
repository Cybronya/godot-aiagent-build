# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_card_game/components/c_slap_window.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Tag component — while present on the Match, the table can be slapped
## (real-life WAR: everyone slaps the pile). Stamped when a WAR is decided,
## removed either by the slap itself (InputSystem) or when the pot sweep
## beat arrives (ResolveSystem._award). A fast click during the window
## snatches cards off the CPU's deck.
class_name C_SlapWindow
extends Component
