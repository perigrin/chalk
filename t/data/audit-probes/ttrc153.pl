my $x = "a"; sub c { $x = 9; "c" } print $x =~ tr/z/b/r, c(), "\n";
