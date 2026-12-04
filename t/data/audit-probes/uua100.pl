my $s = "abc"; my $b = index($s, "a") >= 0; my $c = index($s, "z") < 0; my $d = index($s, "b") > 0; print "$b|$c|$d\n";
