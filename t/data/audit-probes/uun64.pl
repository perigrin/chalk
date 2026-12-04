my $s = "aab"; $s =~ /a/g; my @m = $s =~ /b/g; print defined pos($s) ? "d" : "u", scalar(@m), "\n";
