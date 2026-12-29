# ABOUTME: RegexCapture node — reads capture group N ($1.., or 0: $&) of a regex match.
# ABOUTME: inputs[0] is the RegexMatch/Match node; the value is a slot of that match's result.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Value;

class Chalk::IR::Node::RegexCapture :isa(Chalk::IR::Value) {
    # Capture group number, as perl numbers them: 0 is the whole match ($&).
    field $n :param :reader;

    method operation() { 'RegexCapture' }
    method staleness_kind() { 'opaque' }
    sub identity_kind ($) { 'hash_consed' }

    method content_hash() {
        return join('|', 'RegexCapture', "n=$n", $self->_serialize_inputs());
    }
}
