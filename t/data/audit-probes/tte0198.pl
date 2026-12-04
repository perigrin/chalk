my @x = (1, 2); sub c { unshift(@x, 9); "c" } my $s = $x[0] . "," . c(); print "$s\n";
