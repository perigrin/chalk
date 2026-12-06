my @x = ("a"); sub c { $x[0] = 9; "c" } my $s = ($x[0] =~ s/z/b/r) . c(); print "$s\n";
