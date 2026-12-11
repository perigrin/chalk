use v5.42; use experimental 'class'; class P { field $n = 'ab'; method m { for my $e ($n) { $e =~ s/a/A/ if $e =~ /a/ } $n } } print P->new->m, "\n";
