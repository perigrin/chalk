# ABOUTME: The way out of a block a call takes when its callee leaves it (`last LABEL` ending
# ABOUTME: the sub, Test::More's skip): on the chain after the call; its edge joins the block's end.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';
use Chalk::IR::Node;
class Chalk::IR::Node::Leave :isa(Chalk::IR::Node) {
    field $kind  :param :reader;
    field $label :param :reader;
    method operation() { 'Leave' }
    method is_fixed() { return true }
}
1;
