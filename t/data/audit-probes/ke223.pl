use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $f = sub { $n }; $n =~ s/a/A/; $f->() } } print P->new->m, "\n";
