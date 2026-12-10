use v5.42; use experimental 'class'; class P { field $n = "ab\n"; method m { for my $e ($n) { chomp $e; print "[$e]" } $n } } print P->new->m, "\n";
