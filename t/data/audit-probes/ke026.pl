use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { for my $e ($n) { $e .= 'z'; print "$n " } $n } } print P->new->m, "\n";
