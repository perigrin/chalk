use v5.38; use experimental 'class'; class P { field $n :reader = 'ab'; method m { for my $e ($n) { $e =~ s/a/A/ } } } my $o = P->new; $o->m; print $o->n, "\n";
