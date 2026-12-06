my %x = (k => 1); sub c { $x{k} = 9; "c" } my $s = (values %x) . c(); print "$s\n";
