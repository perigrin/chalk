use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { $n =~ y/a-z//d; length $n } } print P->new->m, "\n";
