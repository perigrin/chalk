use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { tr/a/A/ for $n; $n } } print P->new->m, "\n";
