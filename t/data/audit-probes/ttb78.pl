my $s = "aab"; my $i = 0; while ($i++ < 2) { $s =~ /a/g; } print pos($s), "\n";
