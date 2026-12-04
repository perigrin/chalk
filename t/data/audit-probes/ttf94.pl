my $s = "aab"; $s =~ /a/g; $s =~ /z/gc; print defined pos($s) ? "d" . pos($s) : "u", "\n";
