my $x = 1; my $z; my $s = join ",", map { $_ // "u" } ($z // $x), do { $x = 9; "d" }; print "$s\n";
