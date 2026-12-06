my $x = "a"; sub c { $x = 9; "c" } print $x =~ s/a/b/r =~ s/y/c/r, c(), "\n";
