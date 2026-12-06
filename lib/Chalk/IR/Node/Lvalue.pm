# ABOUTME: B::SoN's magic lvalue place: a substr of a scalar variable [variable, offset, length] or an
# ABOUTME: array's last index $#a [array], which a foreach, map or grep alias is bound to.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::Node::Access;

class Chalk::IR::Node::Lvalue :isa(Chalk::IR::Node::Access) {
    # `substr` or `arylen`: perl's PVLV of type `x` or `#`. Always a place --
    # lowered to an alias whose read is the substring or the last index then,
    # whose store splices the string or sets the length (t2_lv_alias,
    # t2_arylen_alias; producer docs/research/2026-12-06-a-magic-lvalue-place.md).
    # Each is its own (per-call identity): two items are two PVLVs.
    field $kind :param :reader;
    method operation() { 'Lvalue' }
    method content_hash() { return join('|', 'Lvalue', "kind=$kind", $self->_serialize_inputs()) }
}
