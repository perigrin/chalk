use v5.38; use experimental 'class'; class P { field $n; method m ($v) { my $k = chop($n = $v); "$k $n" } } print P->new->m('abc'), "\n";
