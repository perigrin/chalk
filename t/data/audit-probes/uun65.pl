my $s = "aab"; pos($s) = 1; my @m = $s =~ /a/g; print scalar(@m), defined pos($s) ? "d" : "u", "\n";
