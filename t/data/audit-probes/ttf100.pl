my $s = "aab"; pos($s) = 1; $s =~ /a/g; print pos($s), "\n";
