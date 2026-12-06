my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } sub r { return ($x =~ s/$w/b/r, c()) } print join(",", map { $_ // "u" } r()), "\n";
