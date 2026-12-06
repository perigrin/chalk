my $x = "ab"; sub c { "c" } my ($p, $q) = ($x =~ /(a)/, c()); print "$p $q\n";
