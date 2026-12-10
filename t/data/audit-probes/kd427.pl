use v5.38; use experimental 'class'; class P { field $n; method m ($v) { my $q = \($n = $v); $$q .= 'z'; $n } } print P->new->m('ab'), "\n";
