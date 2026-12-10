use v5.38; use experimental 'class'; class P { field $n :param = 'ab'; method m { $n =~ s/a/A/; $n } } print P->new(n => 'xa')->m, "\n";
