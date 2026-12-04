my $r = {a => 1}; sub c { $r->{a} = 9; "c" } my $s = $r->{a} . "," . c(); print "$s\n";
