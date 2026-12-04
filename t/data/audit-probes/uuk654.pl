my $x = 1; sub rx { return $x } my @o; for my $e (rx()) { $x = 9; push @o, $e // "u" } print "@o\n";
