# ABOUTME: B::SoN's FieldInit -- perl's initfield: a field of a new object set (inputs: the object,
# ABOUTME: the value), before the object is seen. field_index is perl's fieldix, as FieldAccess's.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::IR::Value;
class Chalk::IR::Node::FieldInit :isa(Chalk::IR::Value) {
    field $field_index :param :reader;
    field $field_stash :param :reader;
    method operation() { 'FieldInit' }

    method is_memory_version() { return 1 }
    method staleness_kind() { 'opaque' }
    method is_fixed() { return true }
}
