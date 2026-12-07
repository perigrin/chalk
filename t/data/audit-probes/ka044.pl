sub two { (1, 2) } sub none { () } print( (two() ? "t" : "f"), (none() ? "t" : "f"), scalar(my @x = two()), "\n");
