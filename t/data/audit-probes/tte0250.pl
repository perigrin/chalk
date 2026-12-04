my @x = (1, 2); my $i = 0; sub c { $x[0] = 9; "c" } my @o; for my $e ($x[$i], c()) { push @o, $e // "u" } print "@o\n";
