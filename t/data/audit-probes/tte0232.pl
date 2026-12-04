my @x = (1, 2); my $i = 0; sub c { $i = 1; "c" } my $s = $x[$i] . "," . c(); print "$s\n";
