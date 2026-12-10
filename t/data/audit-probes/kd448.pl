use v5.38; use experimental 'class'; class P { field $n = 'aab'; method m { my $c = $n =~ s/a/A/g; "$c $n" } } print P->new->m, "\n";
