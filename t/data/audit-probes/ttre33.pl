use v5.38; use experimental 'class'; class P { method n { builtin::blessed($self) } } class Q :isa(P) { } say P->new->n, Q->new->n;
