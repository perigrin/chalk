use v5.38; use experimental 'class'; class P { field $n = 'ab'; method m { my $q = \(my $t = $n); "$q" =~ /SCALAR/ ? 'ok' : 'no' } } print P->new->m, "\n";
