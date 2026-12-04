use v5.38; use experimental 'class'; class P { method who { __CLASS__ . ":" . ref($self) } } class Q :isa(P) { method who { "Q>" . $self->SUPER::who() } } say P->new->who, " ", Q->new->who;
