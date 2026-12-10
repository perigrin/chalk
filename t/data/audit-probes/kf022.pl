use v5.42; use experimental 'class'; class P { field $n = 'ab'; method m { for my $e ($n) { chop $e; print "[$e $n]" } $n } } print P->new->m, "\n";
