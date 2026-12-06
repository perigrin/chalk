my $x = "a"; sub c { $x = 9; "c" } print $x =~ s/z/b/r =~ s/y/c/r, c(), "\n";
