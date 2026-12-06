use v5.38; use experimental 'class'; class P { method m { ref($self) eq __CLASS__ ? "eq" : "ne" } } class Q :isa(P) { } say P->new->m, Q->new->m;
