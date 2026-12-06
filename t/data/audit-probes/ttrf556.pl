my @x = (1, 2); for (@x) { undef $x[0]; print $_ // "u", "\n" }
