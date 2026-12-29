# ABOUTME: Struct reference constructor; its producer (StructPromotion) is deleted, Target::Perl still lowers it.
# ABOUTME: Represents a promoted hash-to-struct with a named schema and field values.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::Value;

class Chalk::IR::Node::StructRef :isa(Chalk::IR::Value) {
    method operation() { 'StructRef' }
    method staleness_kind() { 'opaque' }
    sub identity_kind ($) { 'hash_consed' }
}
