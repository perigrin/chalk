my $s = "aab"; for (1..2) { $s =~ /a/g } print pos($s) // "u", "\n";
