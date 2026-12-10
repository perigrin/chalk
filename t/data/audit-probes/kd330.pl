use v5.38; use experimental 'class'; class P { field $n; method m ($v) { substr($n = $v, 0, 1, 'Z'); $n } } print P->new->m('ab'), "\n";
