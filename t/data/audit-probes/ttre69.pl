use v5.38; use experimental 'class'; class P { method m { __CLASS__ } } package Q { our @ISA; } class S :isa(P) { method m { "S" . $self->SUPER::m } } say S->new->m;
