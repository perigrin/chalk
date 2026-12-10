use v5.38; use experimental 'class'; class P { field $n = 1; method m { my $f = sub { $n += $_[0] }; $f->($_) for 1 .. 3; $n } } print P->new->m, "\n";
