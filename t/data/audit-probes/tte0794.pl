my @x = (1, 2); my $r = \@x; sub c { $x[0] = 9; "c" } my @o; for my $e ($$r[0], c()) { push @o, $e // "u" } print "@o\n";
