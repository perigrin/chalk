use v5.38; use experimental 'class'; class P { method who { "P" } method hi { "hi " . $self->who } } class Q :isa(P) { method who { "Q" } } say P->new->hi, ", ", Q->new->hi;
