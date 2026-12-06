use v5.38; use experimental 'class'; class P { method m { __CLASS__ } } class Q :isa(P) { method n { $self->m . "/" . __CLASS__ } } class R :isa(Q) { } say Q->new->n, " ", R->new->n;
