my $x = "a"; sub c { $x = 9; "c" } my $r = [$x =~ s/a/b/r, c()]; print "@$r\n";
