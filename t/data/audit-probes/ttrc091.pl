my %x = (k => "a"); sub c { $x{k} = 9; "c" } sub r { return ($x{k} =~ s/z/b/r, c()) } print join(",", map { $_ // "u" } r()), "\n";
