use v5.38; use experimental 'class'; class P { field $n = 'aab'; method m { my $c = 0; $c++ while $n =~ s/a//; "$c $n" } } print P->new->m, "\n";
