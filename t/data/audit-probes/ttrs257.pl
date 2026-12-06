my $x = "ab"; sub c { "c" } my @l = ($x =~ /z/, c()); print scalar(@l), "\n";
