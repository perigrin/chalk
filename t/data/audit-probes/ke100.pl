use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { for my $e ($n) { $e =~ s/a/A/; print "$n " } $n } } print P->new->m, "\n";
