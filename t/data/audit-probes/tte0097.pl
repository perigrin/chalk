my $x = 1; my $r = \$x; sub c { $$r = 9; "c" } my @o; for my $e ($x, c()) { push @o, $e // "u" } print "@o\n";
