use v5.38; use experimental 'class'; class P { method m { __CLASS__ } } class Q :isa(P) { method m { "Q:" . $self->SUPER::m() } } say P->new->m, " ", Q->new->m;
