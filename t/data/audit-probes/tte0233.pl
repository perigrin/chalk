my @x = (1, 2); my $i = 0; sub c { $i = 1; "c" } my @o; for my $e ($x[$i], c()) { push @o, $e // "u" } print "@o\n";
