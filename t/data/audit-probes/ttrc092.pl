my %x = (k => "a"); sub c { $x{k} = 9; "c" } my $t = [$x{k} =~ s/z/b/r, c()]; print join(",", map { $_ // "u" } @$t), "\n";
