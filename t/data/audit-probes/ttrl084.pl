our $g = 1; { local $g; print defined $g ? "d" : "u" } print $g, "\n";
