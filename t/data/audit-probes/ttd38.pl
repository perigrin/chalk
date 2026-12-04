use v5.38; use experimental 'class'; class B1 { method name { "b" } method hi { "hi " . $self->name } } class D1 :isa(B1) { method name { "d" } } say D1->new->hi, B1->new->hi;
