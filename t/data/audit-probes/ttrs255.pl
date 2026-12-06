my $x = "ab"; sub c { "c" } my $t = [$x =~ /(a)(b)/, c()]; print "@$t\n";
