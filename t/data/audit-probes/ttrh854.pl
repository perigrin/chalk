my %x = (k => 1); local $x{k}; my @l = ($x{k}++, $x{k}++, $x{k}); print join(",", map { $_ // "u" } @l), "\n";
