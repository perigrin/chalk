# ABOUTME: One block of a program's T1 nodes: those to lower, in order, the merges it starts with, the
# ABOUTME: value it branches on, and the blocks it goes to. Chalk::Target::LLVM::Order makes them.
use 5.42.0;
use utf8;
use experimental 'class';

class Chalk::Target::LLVM::Order::Block {
    field $phis  :param;
    field $nodes :param;
    field $test  :param :reader = undef;    # what an If branches on
    field $next  :param;                    # none, one, or where $test is true, then where it is false

    method phis ()  { return $phis->@* }
    method nodes () { return $nodes->@* }
    method next ()  { return $next->@* }
}

1;
