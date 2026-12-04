my $s = "aab"; pos($s) = 1; $s =~ /a/g; print pos($s), "\n"; pos($s) = 0; my @m = $s =~ /a/g; print scalar(@m), defined pos($s) ? "d" : "u", "\n";
