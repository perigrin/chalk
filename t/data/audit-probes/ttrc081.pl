my @x = ("a"); sub c { $x[0] = 9; "c" } print $x[0] =~ s/z/b/r, c(), "\n";
