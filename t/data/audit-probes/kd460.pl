use v5.38; use experimental 'class'; class P { field $n = 3; method m { $n **= 2; $n <<= 1; $n } } print P->new->m, "\n";
