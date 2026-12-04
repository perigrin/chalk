my $x = 1; my $r = \$x; sub c { $x = 9; "c" } my @o; for my $e ($$r, c()) { push @o, $e // "u" } print "@o\n";
