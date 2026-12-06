my %x = (k => "a"); my @l = ($x{k}++, $x{k}++, $x{k}); print join(",", map { $_ // "u" } @l), "\n";
