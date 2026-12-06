my $x = 1; sub c { $x = 9; 2 } my $s = $x < c() ? "lt" : "ge"; print "$s\n";
