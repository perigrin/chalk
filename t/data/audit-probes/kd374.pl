use v5.38; use experimental 'class'; class P { field $n; method m ($v) { ($n = $v) =~ s/a/A/; my $t = $n; $t } } print P->new->m('ab'), "\n";
