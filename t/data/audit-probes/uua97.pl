my $s = "abc"; (substr($s, 0, 1), substr($s, -1)) = ("X", "Y"); print "$s\n";
