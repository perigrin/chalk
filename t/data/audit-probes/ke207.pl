use v5.38; use experimental 'class'; class P { field $n = 'ab'; field $m = 'cd'; method m { for my $e ($n, $m) { $e =~ s/./X/ } "$n$m" } } print P->new->m, "\n";
