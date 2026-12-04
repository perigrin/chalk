my %x = (a => 1); my $s = join ",", @x{"a"}, do { $x{a} = 9; "d" }; print "$s\n";
