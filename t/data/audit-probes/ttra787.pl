my @x = (2, 1); sub c { $x[1] = 9; "c" } my $s = join("", sort { $a <=> $b } @x, c()) . "!"; print "$s\n";
