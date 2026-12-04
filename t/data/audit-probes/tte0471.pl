my $x = 1; my $z = 0; sub c { $x = 9; "c" } my @o; for my $e (($z ? 0 : $x), c()) { push @o, $e // "u" } print "@o\n";
