use v5.38; use experimental 'class'; class P { field $c; ADJUST { $c = __CLASS__ } method c { $c } } class Q :isa(P) { } say P->new->c, Q->new->c;
