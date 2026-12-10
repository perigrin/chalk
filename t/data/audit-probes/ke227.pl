use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $f = sub { for my $e ($n) { $e .= 'z' } }; $f->(); $n } } print P->new->m, "\n";
