use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { $n =~ tr/a/A/; $n } } print P->new->m, "\n";
