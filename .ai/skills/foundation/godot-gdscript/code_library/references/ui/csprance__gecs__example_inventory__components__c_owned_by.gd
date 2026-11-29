# Source:  https://github.com/csprance/gecs/blob/8d2d2b2ddc21b2825712e17419192cedca3d4dd3/example_inventory/components/c_owned_by.gd
# Repo:    csprance/gecs (star 630) | License: CC0-1.0 | Collected: 2026-11-29
# Commit:  8d2d2b2ddc21
## Relationship key: [i]item OwnedBy owner[/i]. This IS the inventory.
##
## There is no container component and no slot array anywhere in this example:
## "the hero's inventory" is purely the query
## [code]q.with_relationship([Relationship.new(C_OwnedBy.new(), hero)])[/code]
## (see [method ItemQueries.in_inventory_of]). Adding the relationship puts an
## item in an inventory; removing the entity takes it out.
class_name C_OwnedBy
extends Component
