use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { (my $x = $n) .= 'z'; "$x $n" } } print P->new->m, "\n";
