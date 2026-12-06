my %x = (k => 1); sub c { delete $x{k}; "c" } my $s = (exists $x{k}) . c(); print "$s\n";
