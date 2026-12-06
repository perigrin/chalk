my %x = (k => 1); for (values %x) { $x{k} = 9; print $_ // "u", "\n" }
