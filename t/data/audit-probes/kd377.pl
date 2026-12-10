use v5.38; use experimental 'class'; class P { field $n; method m ($v) { $n = $v; $n =~ s/a/A/; $n } } print P->new->m('ab'), "\n";
