my $s = "abc"; print 0 <= index($s, "a") ? "y" : "n", -1 == index($s, "a") ? "y" : "n", -1 != index($s, "z") ? "y" : "n", -1 < index($s,"c") ? "y" : "n", "\n";
