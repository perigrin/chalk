my %x = (k => "a"); sub c { $x{k} = 9; "c" } my %t = (v => $x{k} =~ s/z/b/r, w => c()); print $t{v} // "u", "\n";
