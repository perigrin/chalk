use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { for my $e ($n) { $n .= 'y'; print "$e " } $n } } print P->new->m, "\n";
