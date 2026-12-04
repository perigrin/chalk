my ($x, $y) = (1, 2); sub c { $y = 9; "c" } my @o; for my $e (($x, $y), c()) { push @o, $e // "u" } print "@o\n";
