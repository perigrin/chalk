my $x = {k => [1]}; print join(",", map { $x->{k}[0] = 9; $_ // "u" } $x->{k}[0]), "\n";
