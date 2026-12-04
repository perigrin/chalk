my %x = (k => "a"); sub c { $x{k} = 9; "c" } my @l = (($x{k} =~ s/a/b/r), c()); print "@l\n";
