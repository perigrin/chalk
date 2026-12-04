my $x = 1; sub c { $x++; "c" } my @o; for my $e ($x, c()) { push @o, $e // "u" } print "@o\n";
