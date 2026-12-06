my %x = (k => 1); sub c { $x{k} = 9; "c" } my $s = (delete $x{k}) . c(); print "$s\n";
