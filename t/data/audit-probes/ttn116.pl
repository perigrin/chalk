use v5.38; use experimental 'class'; class P { method m { __CLASS__->name } sub name { "p" } } class Q :isa(P) { sub name { "q" } } say P->new->m, Q->new->m;
