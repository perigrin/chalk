use v5.38; use experimental 'class'; class P { method n { $self isa P ? "p" : "x" } } class Q :isa(P) { } say P->new->n, Q->new->n;
