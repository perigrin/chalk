my $x = "a1b2"; sub c { "c" } my @l = ($x =~ /(\d)/g, c()); print "@l\n";
