# ABOUTME: Numeric three-way comparison node in the Chalk IR.
# ABOUTME: Binary data node wrapping the <=> operator.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Node::BinOp;

class Chalk::IR::Node::NumCmp :isa(Chalk::IR::Node::BinOp) {
    method operation() { 'NumCmp' }
    method staleness_kind() { 'transparent' }
    sub identity_kind ($) { 'hash_consed' }
    method op_str()    { '<=>' }
    # PERL'S <=> IS UNDEF where an operand is NaN (pp_ncmp), not 0.
    method may_be_undef() { 1 }
}
