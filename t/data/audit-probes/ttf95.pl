my $s = "aab"; $s =~ /a/g; $s .= "c"; print defined pos($s) ? "d" : "u", "\n";
