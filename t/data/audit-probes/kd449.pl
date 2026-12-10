use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $r = $n =~ s/a/A/r; "$r $n" } } print P->new->m, "\n";
