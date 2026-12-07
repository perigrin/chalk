use v5.38; use experimental 'class'; class A { method s { "A" } } class Bb :isa(A) { method s { "B" . $self->SUPER::s() } } say Bb->new->s;
