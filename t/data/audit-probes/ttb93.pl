my $s = "aab"; for (1..2) { $s =~ /a/g; } pos($s) = 0; $s =~ /a/g; print pos($s), "\n";
