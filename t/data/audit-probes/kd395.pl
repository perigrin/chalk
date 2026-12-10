use v5.38; use experimental 'class'; class P { field $n = 1; method m ($v) { ($n = $v) += 2; $n } } print P->new->m(5), "\n";
