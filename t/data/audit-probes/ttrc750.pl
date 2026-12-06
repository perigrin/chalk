my $x = "a"; sub c { $x = "z"; "c" } sub r { return ($x =~ /(a)/, c()) } print join(",", map { $_ // "u" } r()), "\n";
