my $x = "ab"; sub c { $x =~ s/a/Q/; "c" } print sprintf("%s|%s", $x, c()), "\n";
