use v5.38; use experimental 'class'; class P { method m { __CLASS__ } } class Q :isa(P) { } class R :isa(Q) { } say P->new->m, Q->new->m, R->new->m;
