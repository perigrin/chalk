my $x = "ab"; sub c { "c" } my @l = (c(), $x =~ /(a)(b)/); print "@l\n";
