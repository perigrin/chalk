use v5.38; use experimental 'class'; class P { field $c; ADJUST { $c = "p" } method c { $c } } class Q :isa(P) { field $d; ADJUST { $d = $self->c . "q" } method d { $d } } say Q->new->d;
