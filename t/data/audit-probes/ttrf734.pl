my $x = [1, 2]; for (@$x) { $x->[0] = 9; print $_ // "u", "\n" }
