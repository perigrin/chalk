my $x = 1; my $z = 5; my $r = \$x; sub c { $r = \$z; "c" } my @o; for my $e ($$r, c()) { push @o, $e // "u" } print "@o\n";
