my $x = "a"; sub c { $x = 9; "c" } sub r { return ($x =~ s/z/b/r =~ s/y/c/r, c()) } print join(",", map { $_ // "u" } r()), "\n";
