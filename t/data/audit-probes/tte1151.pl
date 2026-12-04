my $x = 1; my @q = (\$x); sub c { $x = 9; "c" } my @o; for my $e (${$q[0]}, c()) { push @o, $e // "u" } print "@o\n";
