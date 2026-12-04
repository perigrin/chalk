my $s = "aaa"; $s =~ /a/g; print pos($s), "\n"; $s =~ /a/g; print pos($s), "\n"; $s =~ /b/g; print defined pos($s) ? "d" : "u", "\n";
