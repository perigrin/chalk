use v5.38; use experimental 'class'; class P { field $n; method m ($v) { ($n = $v) **= 2; $n } } print P->new->m(3), "\n";
