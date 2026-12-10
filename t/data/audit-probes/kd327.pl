use v5.38; use experimental 'class'; class P { field $n; method m ($v) { chomp($n = $v); $n } } print P->new->m("ab\n"), "|\n";
