use v5.38; use experimental 'class'; class P { method m { my $c = __CLASS__; $c } } class Q :isa(P) { } say P->new->m, Q->new->m;
