my @x = (1, 2); sub c { $x[1] = 9; "c" } my $s = ($x[$#x]) . c(); print "$s\n";
