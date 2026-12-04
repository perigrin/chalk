my $s = "aab"; $s =~ /a/g; print $s =~ /\Ga/gc ? "y" : "n", $s =~ /\Ga/gc ? "y" : "n", pos($s), "\n";
