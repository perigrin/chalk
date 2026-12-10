use v5.38; use experimental 'class'; class P { field $n; method m ($v) { for my $e ($n = $v) { $e .= 'z' } $n } } print P->new->m('ab'), "\n";
