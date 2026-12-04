my $s = "aab"; $s =~ /a/g; my $t = $s; print defined pos($t) ? "d" : "u", pos($s), "\n";
