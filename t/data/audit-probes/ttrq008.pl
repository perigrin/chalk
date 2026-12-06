our $x = 1; sub rd { our $al; $al } *al = \$x; print rd(); $x = 2; print rd(), "\n";
