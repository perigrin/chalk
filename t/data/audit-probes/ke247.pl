use v5.38; use experimental 'class'; class P { field $n = 'Az'; method m { $n++; $n } } print P->new->m, "\n";
