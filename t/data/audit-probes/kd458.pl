use v5.38; use experimental 'class'; class P { field $n = 0; method m { $n ||= 'q'; $n } } print P->new->m, "\n";
