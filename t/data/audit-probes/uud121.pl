my @a = (1,2,3); my @l = ($a[$#a], pop @a); print join(",", map { $_ // "u" } @l), "\n";
