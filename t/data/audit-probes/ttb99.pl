my $s = "aab"; do { $s =~ /a/g; } for 1..2; print pos($s), "\n";
