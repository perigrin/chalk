use v5.38; use experimental 'class'; class P { method m { my %d = (P => "base", Q => "derived"); $d{+__CLASS__} } } class Q :isa(P) { } say P->new->m, Q->new->m;
