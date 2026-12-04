my $x = "ab"; sub c { $x =~ s/a/Q/; "c" } sub r { return ($x, c()) } print join(",", map { $_ // "u" } r()), "\n";
