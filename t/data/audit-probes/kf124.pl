use v5.42; use experimental 'class'; class P { field %n = (a => 'ab'); method m { for my $e (values %n) { substr($e, 0, 1, 'Q') } $n{a} } } print P->new->m, "\n";
