use v5.38; use experimental 'class'; class P { method m { my $x = 1; if ($x) { return __CLASS__ } "no" } } class Q :isa(P) { } say P->new->m, Q->new->m;
