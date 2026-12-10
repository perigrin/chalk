use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $x; ($x = $n) =~ tr/a/A/; ($x = $n) += 0 if 0; chop(my $y = $n); "$x $y $n" } } print P->new->m, "\n";
