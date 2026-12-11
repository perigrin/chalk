use v5.42; use experimental 'class'; class P { field $n = 'ab'; method m { for my $e ($n) { substr($e, 0, 1) = 'Q'; print "[$e $n]" } $n } } print P->new->m, "\n";
