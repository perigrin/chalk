my @x = (1, 2); sub c { $x[0] = 9; "c" } my @o; for my $e ($x[0], c()) { push @o, $e // "u" } print "@o\n";
