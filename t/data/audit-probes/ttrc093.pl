my %x = (k => "a"); sub c { $x{k} = 9; "c" } print $x{k} =~ s/z/b/r, c(), "\n";
