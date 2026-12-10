use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { substr($n, 0, 1) = 'Z'; $n } } print P->new->m, "\n";
