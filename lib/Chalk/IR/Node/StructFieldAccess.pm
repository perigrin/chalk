# ABOUTME: Struct field access node; its producer (StructPromotion) is deleted, Target::Perl still lowers it.
# ABOUTME: Accesses a named field on a promoted struct (distinct from class FieldAccess).
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

use Chalk::IR::Value;

class Chalk::IR::Node::StructFieldAccess :isa(Chalk::IR::Value) {
    method operation() { 'StructFieldAccess' }
    method staleness_kind() { 'opaque' }
    sub identity_kind ($) { 'hash_consed' }
}
