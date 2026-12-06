my @x = (1, 2); sub c { $x[1] = 9; "c" } my $s = join("", $x[1], c()) . "!"; print "$s\n";
