my $x = "a"; sub c { $x = 9; "c" } sub r { return (lc($x) =~ s/z/b/r, c()) } print join(",", map { $_ // "u" } r()), "\n";
