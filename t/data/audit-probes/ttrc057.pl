my $x = "a"; sub c { $x .= "q"; "c" } print ($x =~ s/z/b/r), c(), "\n";
