my $s = "aab"; $s =~ /a/g; $s = "new"; print defined pos($s) ? "d" : "u", "\n"; $s =~ /n/g; $s .= "x"; print defined pos($s) ? "d" : "u", "\n";
