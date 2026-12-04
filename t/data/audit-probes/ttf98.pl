my $s = "aab"; $s =~ /a/g; print pos($s); $s =~ /a/g; print pos($s); print $s =~ /a/g ? "m" : "n", defined pos($s) ? "d" : "u", "\n";
