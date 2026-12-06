"abc" =~ /(b)/; sub m2 { "xyz" =~ /(y)/; $1 } print m2(), $1, "\n";
