my $s = "aab"; { $s =~ /a/g; $s =~ /a/g; } print pos($s), "\n";
