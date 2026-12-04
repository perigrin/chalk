my @x = (1, 2); sub c { push(@x, 9); "c" } my @o; for my $e (pop(@x), c()) { push @o, $e // "u" } print "@o\n";
