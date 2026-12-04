use v5.38; use experimental 'class'; class P { method m { "p" } method n { $self->m } } class Q :isa(P) { method m { "q" } } class R :isa(Q) { } say P->new->n, Q->new->n, R->new->n, ref(R->new);
