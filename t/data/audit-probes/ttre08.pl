use v5.38; use experimental 'class'; class P { method m { __CLASS__ eq __PACKAGE__ ? "base" : "sub" } } class Q :isa(P) { } say P->new->m, Q->new->m;
