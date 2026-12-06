my $x = "a"; sub c { $x = 9; "c" } sub r { return ($x =~ s/z/b/gr, c()) } print join(",", map { $_ // "u" } r()), "\n";
