my $s = "abcdef"; substr($s, 0, 1) = "X"; substr($s, -1) = "YZ"; print "$s\n"; substr($s, 1, 2, ""); print "$s\n";
