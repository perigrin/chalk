use v5.38; use experimental 'class'; class P { method m { my @r; for my $i (1 .. 2) { push @r, __CLASS__ . $i } "@r" } } class Q :isa(P) { } say P->new->m, "|", Q->new->m;
