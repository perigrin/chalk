use v5.38; use experimental 'class'; class P { field $n; method m ($v) { my $q = \$n; ($n = $v) =~ s/a/A/; $$q } } print P->new->m('ab'), "\n";
