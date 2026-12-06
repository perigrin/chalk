my $x = "a"; sub c { $x =~ /a/g; "c" } sub r { return (pos($x), c()) } print join(",", map { $_ // "u" } r()), "\n";
