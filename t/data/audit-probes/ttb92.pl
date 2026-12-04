my $s = "aab"; for (1..2) { $s =~ /a/g; } $s = "zzz"; print defined pos($s) ? "d" : "u", "\n";
