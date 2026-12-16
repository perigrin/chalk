# ABOUTME: B::SoN's NewObject -- a new object of a class of the class feature, its fields unset:
# ABOUTME: the first step of the class's constructor (K::new, built from its MOP). A memory version.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::IR::Value;
class Chalk::IR::Node::NewObject :isa(Chalk::IR::Value) {
    field $class_name :param :reader;
    method operation() { 'NewObject' }

    method is_memory_version() { return 1 }
    method staleness_kind() { 'opaque' }
    method is_fixed() { return true }
}
