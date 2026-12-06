our @x = (1, 2); print scalar(@{*x{ARRAY}}), defined *x{HASH} ? "h" : "nh", defined *nope{ARRAY} ? "a" : "na", "\n";
