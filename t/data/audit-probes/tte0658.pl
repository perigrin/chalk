my $x = 1; my $t; sub c { $t = 9; "c" } my @o; for my $e (($t = $x), c()) { push @o, $e // "u" } print "@o\n";
