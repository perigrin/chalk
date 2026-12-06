my %x = (k => 1); for (values %x) { delete $x{k}; print $_ // "u", "\n" }
