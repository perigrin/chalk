use v5.42; use experimental 'class'; class P { field %n = (a => 'ab', b => 'cd'); method m { for my $e (@n{qw(a b)}) { substr($e, 0, 1, 'Q') } "$n{a}$n{b}" } } print P->new->m, "\n";
