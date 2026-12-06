use v5.38; use experimental 'class'; class P { method m { my $r = ""; $r .= __CLASS__ for 1, 2; $r } } class Q :isa(P) { } say P->new->m, "|", Q->new->m;
