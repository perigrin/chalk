my $s = "aaa"; $s =~ /a/g; $s =~ /b/gc; print pos($s), "\n";
