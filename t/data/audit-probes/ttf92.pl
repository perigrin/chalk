my $s = "aab"; $s =~ /a/g; my $c = () = $s =~ /a/g; print $c, defined pos($s) ? "d" : "u", "\n";
