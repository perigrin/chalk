my $r = [1, 2]; sub c { $r->[0] = 9; "c" } my $s = $r->[0] . "," . c(); print "$s\n";
