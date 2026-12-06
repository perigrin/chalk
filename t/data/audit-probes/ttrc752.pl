my $x = "a"; sub c { $x = "z"; "c" } print $x =~ /(a)/, c(), "\n";
