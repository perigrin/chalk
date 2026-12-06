my $x = "ab"; for ($x) { substr($x, 0, 1) = "z"; print $_ // "u", "\n" }
