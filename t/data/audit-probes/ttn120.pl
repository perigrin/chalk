use v5.38; use experimental 'class'; class P { method m { __CLASS__ eq "Q" ? "sub" : "base" } } class Q :isa(P) { } say P->new->m, Q->new->m;
