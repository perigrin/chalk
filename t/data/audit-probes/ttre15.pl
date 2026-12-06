use v5.38; use experimental 'class'; class P { method m { __CLASS__->can("k") ? "can" : "cannot" } } class Q :isa(P) { sub k { 1 } } say P->new->m, Q->new->m;
