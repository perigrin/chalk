use v5.38; use experimental 'class'; class P { method m { __CLASS__->isa("Q") ? "isQ" : "notQ" } } class Q :isa(P) { } say P->new->m, Q->new->m;
