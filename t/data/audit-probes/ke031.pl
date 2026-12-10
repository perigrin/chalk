use v5.38; use experimental 'class'; class P { field $n = 4; method m { for my $e ($n) { $e += 3; print "$n " } $n } } print P->new->m, "\n";
