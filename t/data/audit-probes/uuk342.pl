our $x = 1; my @o; for my $e (${*x{SCALAR}}) { $x = 9; push @o, $e // "u" } print "@o\n";
