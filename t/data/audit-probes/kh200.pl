my $s = "aXbX"; for my $i (1, 2) { $s =~ /X/gc; print pos($s) } $s =~ /Z/gc; print pos($s), "\n";
