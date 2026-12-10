use v5.42; use experimental 'class'; class P { field $n = 'ab'; method m { for my $e ($n) { my $r = \$e; $$r .= '!'; print "[$e $n]" } $n } } print P->new->m, "\n";
