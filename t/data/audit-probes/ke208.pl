use v5.38; use experimental 'class'; class P { field $n :param = 'ab'; method m { for my $e ($n) { $e =~ tr/a-z/A-Z/ } $n } } print P->new(n => 'xy')->m, "\n";
