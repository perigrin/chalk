my $s = "aab"; for (1..2) { $s =~ /a/gc; } $s =~ /a/gc; print pos($s), "\n";
