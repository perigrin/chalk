my $x = "ab"; for ($x) { pos($x) = 1; print $_ // "u", "\n" }
