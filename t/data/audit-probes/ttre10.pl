use v5.38; use experimental 'class'; class P { method m { my %h = (__CLASS__, 1); join ",", sort keys %h } } class Q :isa(P) { } say P->new->m, Q->new->m;
