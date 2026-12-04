my $x = "a1"; sub c { $x = "b2"; "c" } print sprintf("%s|%s", ($x =~ /(\d)/), c()), "\n";
