my %x = (k => "a"); sub c { $x{k} = 9; "c" } my $s = ($x{k} =~ s/z/b/r) . c(); print "$s\n";
