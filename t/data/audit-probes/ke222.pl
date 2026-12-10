use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $f = sub { $n }; $n .= 'z'; $f->() } } print P->new->m, "\n";
