my @x = (3, 1, 2); sub c { $x[1] = 9; "c" } my @o; for my $e ((sort { $a <=> $b } @x), c()) { push @o, $e // "u" } print "@o\n";
