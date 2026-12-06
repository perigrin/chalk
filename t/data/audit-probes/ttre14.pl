use v5.38; use experimental 'class'; class P { method m { __CLASS__->k } sub k { "pk" } } class Q :isa(P) { sub k { "qk" } } say P->new->m, Q->new->m;
