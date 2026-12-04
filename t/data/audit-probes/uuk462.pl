my $x = "a"; my @o; for my $e (scalar reverse($x)) { $x = 9; push @o, $e // "u" } print "@o\n";
