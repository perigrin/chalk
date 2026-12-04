my $x = 1; my @o; for my $e (grep({ 1 } $x)) { $x = 9; push @o, $e // "u" } print "@o\n";
