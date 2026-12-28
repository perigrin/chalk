# ABOUTME: Where a scope, or a statement, gives up its hold on a value (B::SoN writes one where a program can see it).
# ABOUTME: With no operand it is the end of a statement that called a sub: what its callees handed on goes here.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::IR::Value;
class Chalk::IR::Node::ScopeDrop :isa(Chalk::IR::Value) {
    # A temporary a sub's last statement made: it goes as its CALLER's statement ends.
    field $handed_on :param :reader = 0;
    method operation() { 'ScopeDrop' }
    method staleness_kind() { 'opaque' }
    method is_fixed() { return true }
    # A MEMORY VERSION: it may be a value's end, and run its DESTROY.
    method is_memory_version() { return 1 }
}
