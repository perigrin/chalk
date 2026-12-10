use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { $n x= 2; $n } } print P->new->m, "\n";
