use v5.42; use experimental 'class'; class P { field @n = ('ab', 'cd'); method m { for my $e (@n) { substr($e, 0, 1, 'Q') } "@n" } } print P->new->m, "\n";
