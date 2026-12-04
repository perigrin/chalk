my $x = "a1"; sub c { $x = "b2"; "c" } sub r { return (($x =~ /(\d)/), c()) } print join(",", map { $_ // "u" } r()), "\n";
