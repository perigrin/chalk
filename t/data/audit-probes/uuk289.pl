my %x = (a => 1); my $r = \%x; sub g { $x{a} = 9; join ",", map { $_ // "u" } @_ } print g($r->{a}), "\n";
