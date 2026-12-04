my $s = "abc"; my $v = index($s, "a") != -1; print $v ? "T" : "F", "[$v]\n"; my $w = index($s, "a") == -1; print "[$w]\n";
