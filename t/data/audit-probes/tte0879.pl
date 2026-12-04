my @x = (1, 2); sub c { $x[0] = 9; "c" } my @o; for my $e ((reverse @x), c()) { push @o, $e // "u" } print "@o\n";
