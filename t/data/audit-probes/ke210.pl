use v5.38; use experimental 'class'; class P { field $n = 'ab'; ADJUST { for my $e ($n) { $e =~ s/a/A/ } } method n { $n } } print P->new->n, "\n";
