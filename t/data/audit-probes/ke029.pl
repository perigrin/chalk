use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { for my $e ($n) { $e =~ tr/a/A/; print "$n " } $n } } print P->new->m, "\n";
