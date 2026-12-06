my $x = 1; sub c { $x = 9; 2 } my $s = $x + c(); my $t = $x * c(); print "$s $t\n";
