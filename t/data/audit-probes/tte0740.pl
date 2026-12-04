"a" =~ /(a)/; sub c { "b" =~ /(b)/; "c" } print sprintf("%s|%s", $1, c()), "\n";
