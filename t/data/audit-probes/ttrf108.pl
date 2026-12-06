my $x = "a\n"; for ($x) { chomp $x; print $_ // "u", "\n" }
