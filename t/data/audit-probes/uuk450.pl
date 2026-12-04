my $x = "a"; my @o; for my $e (sprintf("%s", $x)) { $x = 9; push @o, $e // "u" } print "@o\n";
