my $x = [1, 2]; print join(",", map { $x->[0] = 9; $_ // "u" } $x->[0]), "\n";
