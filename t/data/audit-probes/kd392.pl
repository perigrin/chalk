use v5.38; use experimental 'class'; class P { field $n; method m ($v) { my $x = ($n = $v) . 'z'; "$x $n" } } print P->new->m('ab'), "\n";
