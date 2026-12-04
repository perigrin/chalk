my $x = 1; my $y = 5; sub c { ($x, $y) = ($y, $x); "c" } my @o; for my $e ($x, c()) { push @o, $e // "u" } print "@o\n";
