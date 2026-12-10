use v5.38; use experimental 'class'; class P { field $n; method m ($v) { chop($n = $v); chop($n = $v); $n } } print P->new->m('abc'), "\n";
