use v5.38; use experimental 'class'; class P { field $n :reader = 'ab'; method m { $n =~ s/a/A/ } } my $p = P->new; $p->m; print $p->n, "\n";
