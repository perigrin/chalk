# ABOUTME: IR node representing a constant value in the Chalk Sea of Nodes graph.
# ABOUTME: Holds a typed literal (string, integer, etc.) with a stable content_hash.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Value;

class Chalk::IR::Node::Constant :isa(Chalk::IR::Value) {
    field $value      :param :reader;
    field $const_type :param :reader = 'string';
    # A qr//'s flags (B::SoN), or undef. In the hash: qr/a/ and qr/a/i differ.
    field $flags      :param :reader = undef;

    method operation() { 'Constant' }
    method makes_the_same() { return 1 }
    method staleness_kind() { 'opaque' }
    sub identity_kind ($) { 'hash_consed' }

    method content_hash() {
        return join('|', 'Constant',
            "const_type=$const_type",
            "value=" . (defined $value ? $value : 'undef'),
            ( defined $flags ? "flags=$flags" : () ),
            ( $self->is_utf8 ? 'utf8' : () ));
    }

    # Whether it is kept as UTF-8, more bytes than characters: "\x{e9}" is one
    # byte, the same character of UTF-8 source two. (In the hash: equal strings,
    # which `use bytes` tells apart.)
    method is_utf8() {
        return 0 unless defined $value;
        my $characters = length($value);
        use bytes;
        return length($value) != $characters ? 1 : 0;
    }

    # A string or an integer is the one string it spells.
    method const_choices() { return ( $const_type // '' ) =~ /\A(?:string|integer)\z/ ? ( $value // '' ) : () }
    method makes_a_string() { return ( $const_type // '' ) =~ /\A(?:string|integer)\z/ ? 1 : 0 }
    method const_pattern() { return ( $const_type // '' ) =~ /\A(?:string|integer)\z/ ? $value // '' : undef }
}
