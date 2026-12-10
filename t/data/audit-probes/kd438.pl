use v5.38; use experimental 'class'; class P { field $n; method m ($v) { ($n = $v)--; $n } } print P->new->m(5), "\n";
