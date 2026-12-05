# ABOUTME: Perl's immortal yes, no or undef where a consumer aliases it (B::SoN): read-only, a store dies.
# ABOUTME: Its value is its input's; with if_false, only a false value is read-only.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::IR::Value;
class Chalk::IR::Node::ReadOnly :isa(Chalk::IR::Value) {
    field $if_false :param :reader = 0;
    method operation() { 'ReadOnly' }
}
