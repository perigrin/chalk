use v5.38; use experimental 'class'; class P { field $n; method m ($v) { ($n = $v) =~ y/a-z/A-Z/; $n } } print P->new->m('ab'), "\n";
