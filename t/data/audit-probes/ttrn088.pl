my $s = "hello"; substr($s, 0, 1) = "J"; substr($s, -1) = "y!"; substr($s, 1, 1, "E"); print "$s\n";
