my %x = (k => "a"); sub c { $x{k} = 9; "c" } print join(",", map { c(); $_ // "u" } $x{k} =~ s/z/b/r), "\n";
