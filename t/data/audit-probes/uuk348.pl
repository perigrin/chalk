our $x = 1; my $g = \*x; my @o; for my $e ($$g) { $x = 9; push @o, $e // "u" } print "@o\n";
