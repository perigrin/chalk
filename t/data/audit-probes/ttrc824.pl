my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } my $s = (${$w[0]}) . c(); print "$s\n";
