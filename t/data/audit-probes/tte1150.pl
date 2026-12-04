my $x = 1; my @q = (\$x); sub c { $x = 9; "c" } my $s = ${$q[0]} . "," . c(); print "$s\n";
