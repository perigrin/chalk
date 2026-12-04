my %x = (a => 1); my $s = join ",", $x{b}, do { $x{b} = 9; "d" }; print "$s\n";
