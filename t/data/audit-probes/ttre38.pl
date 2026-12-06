use v5.38; use experimental 'class'; class P { field $x :param; method x { $x } } class Q :isa(P) { field $x :param(qx) = 9; method qx { $x } } my $q = Q->new(x => 5); say $q->x, $q->qx;
