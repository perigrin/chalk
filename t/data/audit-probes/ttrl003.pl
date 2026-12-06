my %h; { local $; = "-"; $h{1, 2} = "a" } print join(",", keys %h), "\n";
