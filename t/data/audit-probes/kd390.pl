use v5.38; use experimental 'class'; class P { field $n; method m ($v) { my $l = length($n = $v); "$l $n" } } print P->new->m('ab'), "\n";
