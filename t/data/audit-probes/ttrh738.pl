my $x = {}; my @l = ($x->{a}{b}++, $x->{a}{b}++, $x->{a}{b}); print join(",", map { $_ // "u" } @l), "\n";
