my $x = 1; my $z = 1; my @o; for my $e (($z ? $x : 0)) { $x = 9; push @o, $e // "u" } print "@o\n";
