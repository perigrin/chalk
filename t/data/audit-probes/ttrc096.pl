my %x = (k => "a"); sub c { $x{k} = 9; "c" } my ($p, $q) = ($x{k} =~ s/z/b/r, c()); print $p // "u", "\n";
