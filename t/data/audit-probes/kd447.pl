use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { $n =~ s/a/A/; } method g { $n } } my $p = P->new; $p->m; print $p->g, "\n";
