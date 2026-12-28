# ABOUTME: Length operation node in the Chalk IR.
# ABOUTME: Unary data node producing the length of its operand (string or array).
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Node::UnaryOp;

class Chalk::IR::Node::Length :isa(Chalk::IR::Node::UnaryOp) {
    # `use bytes`: how long perl keeps it inside. In the content hash: the two never merge.
    field $bytes :param :reader = 0;

    method content_hash() {
        return join( '|', 'Length', ( $bytes ? 'bytes' : () ), $self->_serialize_inputs() );
    }

    method operation() { 'Length' }
    method staleness_kind() { 'transparent' }
    sub identity_kind { 'hash_consed' }
    method op_str()    { 'length' }
}
