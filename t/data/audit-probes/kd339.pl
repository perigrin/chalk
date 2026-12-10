use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $x; ($x = $n) =~ s/a/A/; "$x $n" } } print P->new->m, "\n";
