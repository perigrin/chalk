# ABOUTME: CFG exceptional-exit node for a Chalk computation graph.
# ABOUTME: inputs[0] is the exception-args arrayref; control flows via control_in.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Node;

class Chalk::IR::Node::Unwind :isa(Chalk::IR::Node) {
    method operation() { 'Unwind' }
    method staleness_kind() { 'opaque' }
    sub identity_kind ($) { 'hash_consed' }

    # FIXED: a die ABORTS. Absent from %STATEMENT_EFFECT_OPS, which is the gap this method exists to close -- a collapse pass consulting the registry would judge a die-only arm effect-free and fold it into a select
    method is_fixed() { return true }

    # The exception arguments (an arrayref). Control flows through the
    # control_in decoration (set via set_control_in), not through inputs.
    method value() { return $self->inputs->[0] }

    # The block eval that lexically holds this die in its graph (B::SoN's
    # eval_id, also on that eval's Region), or undef.
    field $eval_id :reader = undef;

    method set_eval_id($v) {
        $eval_id = $v;
        return;
    }

    # A RETHROW (B::SoN, design B1): the end of the way out of something that
    # died under a live `local` with no eval of its graph open -- its input
    # the Exc, the restores on that edge before it. The die goes on up.
    field $rethrow :reader = false;

    method set_rethrow($v) {
        $rethrow = $v ? true : false;
        return;
    }

    # A LEAVE (B::SoN): no die but the sub's last statement `last LABEL`,
    # leaving its caller's block of that label; each call to the sub is
    # followed there by a Leave. Lowered as the sub's return.
    field $leave :reader = undef;
    field $label :reader = undef;

    method set_leave( $k, $l ) {
        ( $leave, $label ) = ( $k, $l );
        return;
    }

    # The file and line of its statement (B::SoN), which perl's message
    # names when it does not end in a newline; undef when the wire has none.
    field $file :reader = undef;
    field $line :reader = undef;

    method set_site($f, $l) {
        ($file, $line) = ($f, $l);
        return;
    }
}
