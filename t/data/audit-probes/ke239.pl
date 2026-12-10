use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my sub g { $n .= 'z' } g(); g(); $n } } print P->new->m, "\n";
