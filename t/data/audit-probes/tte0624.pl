my $x = 1; sub c { $x = 9; "c" } my @o; for my $e (($x += 1), c()) { push @o, $e // "u" } print "@o\n";
