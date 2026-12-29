# ABOUTME: Arithmetic negation operation node in the Chalk IR.
# ABOUTME: Unary data node producing the numeric negation of its operand.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Node::UnaryOp;

class Chalk::IR::Node::Negate :isa(Chalk::IR::Node::UnaryOp) {
    # Under `use integer` (B::SoN): the operands are read as IVs, the result wraps.
    field $integer :param :reader = undef;

    method content_hash() { return $integer ? $self->SUPER::content_hash() . '|integer' : $self->SUPER::content_hash() }

    method operation() { 'Negate' }
    method staleness_kind() { 'transparent' }
    sub identity_kind ($) { 'hash_consed' }
    method op_str()    { '-' }
}
