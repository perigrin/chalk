my $x = 1; sub c { $x .= "z"; "c" } my @l = [$x, c()]->@*; print join(",", map { $_ // "u" } @l), "\n";
