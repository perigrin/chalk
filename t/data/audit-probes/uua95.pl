my $s = "abc"; for (substr($s, 0, 1)) { $_ = "Z" } print "$s\n";
