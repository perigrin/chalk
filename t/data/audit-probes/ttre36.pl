use v5.38; use experimental 'class'; class P { method n { $self->isa("Q") ? "q" : "p" } } class Q :isa(P) { } say P->new->n, Q->new->n;
