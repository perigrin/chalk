use v5.38; use experimental 'class'; class P { field $v :param; method v { $v } method eq ($o) { $v == $o->v } } class Q :isa(P) { } say P->new(v => 1)->eq(Q->new(v => 1)) ? "eq" : "ne";
