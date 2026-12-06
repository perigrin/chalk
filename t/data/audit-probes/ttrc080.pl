my @x = ("a"); sub c { $x[0] = 9; "c" } my $t = [$x[0] =~ s/z/b/r, c()]; print join(",", map { $_ // "u" } @$t), "\n";
