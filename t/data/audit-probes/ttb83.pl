my $s = "aab"; sub m1 { $s =~ /a/g; } m1(); m1(); print pos($s), "\n";
