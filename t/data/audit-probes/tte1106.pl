my $x = 0; sub c { $x ||= 5; "c" } my @l = [$x, c()]->@*; print join(",", map { $_ // "u" } @l), "\n";
