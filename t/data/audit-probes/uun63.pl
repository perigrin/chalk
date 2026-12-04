my $s = "aab"; my ($m) = $s =~ /a/g; print defined pos($s) ? "d" : "u", "\n"; my $c = () = $s =~ /a/g; print defined pos($s) ? "d" : "u", "\n";
