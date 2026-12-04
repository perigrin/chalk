our $x = 1; my $s = join ",", map { $_ // "u" } $main::x, do { $x = 9; "d" }; print "$s\n";
