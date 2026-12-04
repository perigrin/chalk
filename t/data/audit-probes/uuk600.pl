my $x = 1; my @o; for my $e (map({ $_ } $x)) { $x = 9; push @o, $e // "u" } print "@o\n";
