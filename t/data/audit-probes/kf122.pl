use v5.42; use experimental 'class'; class P { field $n = 'ab'; field $m = 'cd'; method m { for my $e ($n, $m) { substr($e, 0, 1, 'Q') } "$n$m" } } print P->new->m, "\n";
