use v5.38; use experimental 'class'; class P { field $n; method m ($v) { ($n = $v) += 2; } method g { $n } } my $p = P->new; $p->m(5); print $p->g, "\n";
