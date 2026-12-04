my %h = (a=>1); my $r = \$h{a}; sub g { $$r = 9; join ",", map { $_ // "u" } @_ } print g(delete($h{a})), "\n";
