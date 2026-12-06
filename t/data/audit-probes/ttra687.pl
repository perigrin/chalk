my @x = (1, 2); sub c { $x[1] = 9; "c" } my $s = join("", reverse @x, c()) . "!"; print "$s\n";
