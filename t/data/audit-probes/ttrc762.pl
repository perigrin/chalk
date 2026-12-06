my $x = "a"; sub c { $x = "z"; "c" } sub r { return (($x =~ /(a)/)[0], c()) } print join(",", map { $_ // "u" } r()), "\n";
