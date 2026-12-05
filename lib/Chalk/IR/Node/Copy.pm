# ABOUTME: A new scalar holding its input's value (B::SoN): what a post-increment hands an aliasing consumer.
# ABOUTME: Its value is its input's; a call or alias list makes a fresh cell of it, never the input's place.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::IR::Value;
class Chalk::IR::Node::Copy :isa(Chalk::IR::Value) {
    method operation() { 'Copy' }
}
