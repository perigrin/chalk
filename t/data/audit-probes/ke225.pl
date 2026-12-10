use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $f = sub { $n .= 'z' }; $f->() for 1 .. 2; $n } } print P->new->m, "\n";
