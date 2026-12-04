my $x = 1; my $r = \$x; my @o; for my $e ($$r) { $x = 9; push @o, $e // "u" } print "@o\n";
