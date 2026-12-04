my $x = 1; my @o; for my $e ((1, $x)[1]) { $x = 9; push @o, $e // "u" } print "@o\n";
