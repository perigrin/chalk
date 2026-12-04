my $s = "aab"; $s =~ /a/g; $s =~ /z/g; print defined pos($s) ? "d" : "u", "\n";
