my $x = "a"; sub c { $x .= "q"; "c" } sub r { return (($x =~ s/z/b/r), c()) } print join(",", map { $_ // "u" } r()), "\n";
