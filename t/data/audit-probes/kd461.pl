use v5.38; use experimental 'class'; class P { field $n = 'Zz'; method m { $n++; $n } } print P->new->m, "\n";
