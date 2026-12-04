"ab" =~ /(?<x>a)(b)/n; print defined $1 ? "d$1" : "u", "\n";
