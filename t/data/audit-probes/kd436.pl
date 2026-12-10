use v5.38; use experimental 'class'; class P { field $n; method m ($v) { my $c = ($n = $v) =~ tr/a//; "$c $n" } } print P->new->m('aab'), "\n";
