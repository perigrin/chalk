use v5.38; use experimental 'class'; class P { my $n = 0; field $id = ++$n; method id { $id } } class Q :isa(P) { } say P->new->id, Q->new->id, P->new->id;
