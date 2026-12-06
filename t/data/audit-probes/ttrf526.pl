my @x = (1, 2); print join(",", map { $_++ for @x; $_ // "u" } $x[0]), "\n";
