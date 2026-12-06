my $x = [1, 2]; print join(",", map { undef $x->[0]; $_ // "u" } $x->[0]), "\n";
