my $x = "a"; my $p = qr/z/; sub c { $x = 9; "c" } sub r { return ($x =~ s/$p/b/r, c()) } print join(",", map { $_ // "u" } r()), "\n";
