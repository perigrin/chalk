use v5.42; use experimental 'class'; class P { field $n = 'ab'; method m { substr($n, 0, 1) = 'Q'; $n } } print P->new->m, "\n";
