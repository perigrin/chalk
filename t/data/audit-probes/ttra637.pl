my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } my $s = join("", map { @$_ } @x, c()) . "!"; print "$s\n";
