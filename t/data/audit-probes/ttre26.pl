use v5.38; use experimental 'class'; class P { method m { my @o = map { $_->new } "P", "Q"; join ",", map { $_->n } @o } method n { __CLASS__ } } class Q :isa(P) { } say P->new->m;
