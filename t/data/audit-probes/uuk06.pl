my $x = 1; my $z = 0; my @o; for my $e (($z ? 0 : $x)) { $x = 9; push @o, $e // "u" } print "@o\n";
