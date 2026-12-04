my $s = "aab"; my $i = 0; until ($i++ >= 2) { $s =~ /a/g; } print pos($s), "\n";
