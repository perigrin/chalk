my $x = 1; my $z; sub c { $x = 9; "c" } my @o; for my $e (($z // $x), c()) { push @o, $e // "u" } print "@o\n";
