use v5.38; use experimental 'class'; class P { field $n = 0; method m { for (1 .. 3) { $n++; last if $n == 2 } $n } } print P->new->m, "\n";
