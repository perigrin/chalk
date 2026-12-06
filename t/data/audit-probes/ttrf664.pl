my %x = (k => 1); for ($x{k}) { $_++ for values %x; print $_ // "u", "\n" }
