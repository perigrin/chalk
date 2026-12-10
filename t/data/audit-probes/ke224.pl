use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $f = sub { $n =~ s/a/A/ }; $f->(); $n } } print P->new->m, "\n";
