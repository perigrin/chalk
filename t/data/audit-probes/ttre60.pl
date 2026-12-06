use v5.38; use experimental 'class'; class P { method m { eval { __CLASS__ } } } class Q :isa(P) { } say P->new->m, Q->new->m;
