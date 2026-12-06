use v5.38; use experimental 'class'; class P { method m { __CLASS__->new } } class Q :isa(P) { } say ref(P->new->m), ref(Q->new->m);
