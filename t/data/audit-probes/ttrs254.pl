my $x = "ab"; sub c { "c" } print join(",", $x =~ /(a)(b)/, c()), "\n";
