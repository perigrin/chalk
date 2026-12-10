use v5.38; use experimental 'class'; class P { field $n; method m ($v) { ($n = $v) =~ s/a/A/; } method g { $n } } my $p = P->new; $p->m('ab'); print $p->g, "\n";
