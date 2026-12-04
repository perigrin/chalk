my $x = "a"; my @o; for my $e (join("", $x)) { $x = 9; push @o, $e // "u" } print "@o\n";
