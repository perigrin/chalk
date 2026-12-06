my @x = (1, 2); sub c { push @x, 3; "c" } print $x[-1], c(), "\n";
