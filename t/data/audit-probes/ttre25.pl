use v5.38; use experimental 'class'; class P { method m ($x = __CLASS__) { $x } } class Q :isa(P) { } say P->new->m, Q->new->m, Q->new->m("g");
