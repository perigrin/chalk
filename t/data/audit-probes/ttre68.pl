use v5.38; use experimental 'class'; class P::A { method m { __CLASS__ } } class P::B :isa(P::A) { } say P::A->new->m, " ", P::B->new->m;
