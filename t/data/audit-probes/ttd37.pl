use v5.38; use experimental 'class'; class B1 { field $x :param; method x { $x } } class D1 :isa(B1) { field $y :param; method sum { $self->x + $y } } say D1->new(x => 1, y => 2)->sum;
