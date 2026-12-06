my $x = "ab"; sub c { "c" } sub g { join(",", @_) } print g($x =~ /(a)(b)/, c()), "\n";
