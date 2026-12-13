# ABOUTME: An array's element scalars, taken where it stands (B::SoN): the list a map or grep walks.
# ABOUTME: Its elements are the array's own cells, so a store through one is seen; a shift moves none.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::IR::Value;
class Chalk::IR::Node::AliasList :isa(Chalk::IR::Value) {
    method operation() { 'AliasList' }
}
