my $x = 1; sub c { $x = 9; "c" } my @o; for my $e (($x .= "a"), c()) { push @o, $e // "u" } print "@o\n";
