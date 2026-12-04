my $x = 1; sub rx { $x } my @o; for my $e (rx()) { $x = 9; push @o, $e // "u" } print "@o\n";
